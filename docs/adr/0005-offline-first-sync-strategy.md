# ADR 0005 — Estratégia offline-first e motor de sincronização

- **Estado:** Aceite
- **Data:** 2025-11-23
- **Decisores:** Adamgy Adamo Tembe
- **Relacionado:** ADR 0003 (PostgreSQL), ADR 0006 (multi-tenancy)

## Contexto

A realidade operacional em Pemba inclui internet instável (Starlink Mini
com quedas), cortes de energia e secretarias que trabalham 8 h/dia sem
poder depender da cloud. O EduNexa Desk tem de ser utilizável de forma
integral sem rede. Quando a rede volta, os dados têm de convergir com a
cloud sem duplicar alunos, matrículas, pagamentos, recibos ou notas, e
sem corromper numeração de documentos.

Várias instalações do Desk podem coexistir na mesma escola (secretaria,
direcção, tesouraria em PCs distintos). Duas secretárias podem emitir
recibos em simultâneo sem rede.

O domínio financeiro exige rigor: um recibo emitido não pode ser
silenciosamente alterado nem duplicado. Notas aprovadas não podem ser
sobrescritas por um dispositivo offline desactualizado.

## Decisão

### 5.1 Princípios

1. **Local-first.** Toda a escrita começa em SQLite. A sincronização é
   posterior e assíncrona.
2. **Atomicidade local.** Entidade e evento de outbox gravam na mesma
   transacção SQLite. Ou ambos persistem ou nenhum.
3. **Idempotência ponta-a-ponta.** Cada evento tem `event_id` (UUID v4),
   `idempotency_key` (UUID v4) e `payload_hash` (SHA-256 do payload
   canónico). A API rejeita reenvios com mesma chave e hash diferente.
4. **Append-only para dinheiro.** Pagamentos, recibos e alocações são
   inserções imutáveis. Correcções fazem-se por estorno (nova linha com
   `reverses_*` e `reason`), nunca por `UPDATE` sobre o original.
5. **Versionamento para notas aprovadas.** Uma nota aprovada cria nova
   versão com `approved_by`, `approved_at` e `previous_version_id`. O
   histórico é preservado.
6. **UUIDs v4 gerados localmente.** Nunca sequenciais do servidor para
   chaves primárias. O servidor aceita o UUID do cliente.
7. **Nada de Last-Write-Wins indiscriminado.** Cada entidade define a
   sua política de resolução (§5.6).
8. **Tombsone em vez de DELETE físico.** Eliminações locais escrevem
   `deleted_at`, `deleted_by`, `device_id`. O servidor propaga o tombstone.
9. **Dinheiro em cêntimos inteiros localmente.** Coluna SQLite `INTEGER`
   (centavos). No PostgreSQL, `NUMERIC(19,4)`. Conversão explícita na
   fronteira de sync; nunca `double`.

### 5.2 Fluxo de escrita local

1. Validar input (domínio).
2. Gerar `id`, `idempotency_key`, `event_id`, `created_at`, `device_id`.
3. `BEGIN TRANSACTION` SQLite.
4. Inserir/actualizar entidade.
5. Inserir evento em `outbox_events`.
6. `COMMIT`.
7. UI mostra sucesso imediato.
8. `syncScheduler.notify()` (debounced).

### 5.3 Fluxo de sincronização

Push (Desk → API):

1. Ler até N (ex.: 50) eventos `status = 'pending'` por `created_at ASC`.
2. Enviar `POST /v1/sync/push` com `[{ event_id, idempotency_key, entity_type, entity_id, operation, payload, payload_hash, school_id, device_id, created_at, client_version }]`.
3. API valida: JWT contém `school_id` e `device_id`; `school_id` do payload coincide; dispositivo está activo na licença.
4. Para cada evento: se `idempotency_key` já existe com `payload_hash` igual → **ACked, ignorar**; se hash diferente → **conflito**, evento rejeitado com código `IDEMPOTENCY_HASH_MISMATCH`; se entidade já existe com versão superior (ver §5.6) → **conflito de versão**.
5. Aplicar evento na cloud (transacção por evento, ou lote com savepoint).
6. Escrever em `inbox_events` (cloud) para auditoria e replay.
7. Devolver `[{ event_id, status: 'acked' | 'conflict' | 'rejected', server_entity_version?, reason? }]`.
8. Desk marca `acked` como `status = 'synced'`, guarda `synced_at`. Conflitos vão para `sync_conflicts` e ficam visíveis ao utilizador.

Pull (API → Desk):

1. Desk envia `GET /v1/sync/pull?cursors={entity_stream: last_cursor}&batch_size=200`.
2. API devolve deltas por stream (`students`, `guardians`, `enrollments`, `payments`, `receipts`, `grades`, `attendance`, etc.), ordenados por `(server_updated_at, id)`. O cursor é `updated_at` + `id` (composite, evita empates).
3. Desk aplica deltas em transacção SQLite: se entidade local tem `server_version` inferior → aplica; se superior → gera conflito; se igual → ignora (idempotente).
4. Desk grava novo cursor em `sync_cursors`.
5. Repete até `has_more = false`.

Ordem de push/pull: **pull primeiro, depois push**. Motivo: reduzir conflitos por entidades que o servidor já conhecia mas o Desk não, e garantir que as validações do servidor usam estado mais fresco.

### 5.4 Cursor de sincronização

`sync_cursors` (SQLite e PostgreSQL):

- `device_id` (Desk) ou `client_id` (Portal não sincroniza; só lê).
- `stream` (enum: `students`, `guardians`, `enrollments`, `payments`, `receipts`, `grades`, `attendance`, `classes`, `subjects`, `announcements`, `school_settings`, ...).
- `cursor_updated_at` (TIMESTAMPTZ).
- `cursor_id` (UUID).
- `last_synced_at` (TIMESTAMPTZ).

Cursor é composto `(updated_at, id)` porque `updated_at` sozinho pode
empatar (batch insert, migração, clock skew). O `id` desempata.

### 5.5 Retry, backoff e circuit breaker

- Push/pull: retry com backoff exponencial base 2 s, máximo 5 min, jitter 0–30 s, limite 20 tentativas.
- Falhas 4xx (excepto 408/429): `status = 'failed_permanent'`. UI mostra pendente para acção humana.
- Falhas 5xx e rede: `status = 'failed_retry'`.
- 429: respeitar `Retry-After`.
- Circuit breaker: após 5 falhas consecutivas de rede, suspender sync por 2 min.
- Estado de sync visível na UI: `sincronizado`, `pendente (n)`, `offline`, `erro`.

### 5.6 Política de resolução por entidade

| Entidade | Política | Regra |
|----------|----------|-------|
| `school_settings` | LWW com auditoria | `updated_at` mais recente vence; histórico em `audit_logs` |
| `students`, `guardians` | Merge por campo + auditoria | Conflito só se ambos alteraram o mesmo campo desde o último sync; nesse caso, criação de `sync_conflict` para revisão humana |
| `enrollments` | Servidor vence | Matrícula só é criada na cloud por aprovação; Desk não altera matrícula aprovada offline sem reconfirmação |
| `assessments`, `grades` (não aprovadas) | LWW com versão | Campo `version` incrementa; conflito se servidor tem `version` maior |
| `grades` (aprovadas) | Bloqueado | Nova versão via `POST /grades/:id/revise` com motivo; Desk precisa de estar online para revisões |
| `payments` | Append-only | Nunca `UPDATE`. Conflito só por `idempotency_key` duplicada; correcção = `POST /payments/:id/reverse` |
| `receipts` | Append-only | Igual aos pagamentos; numeração gerida por bloco reservado (§5.7) |
| `attendance_records` | LWW por `(session_id, student_id)` | Última escrita com `recorded_at` mais recente vence |
| `announcements` | Servidor vence | Só a cloud cria comunicados; Desk lê |
| `users`, `roles` | Servidor vence | Gestão de utilizadores exige online |

### 5.7 Numeração de documentos offline (matrículas, recibos)

Problema: várias instalações Desk emitem recibos sem rede. Numeração
sequencial central é impossível offline.

Solução faseada:

**Fase A (v1, piloto):** prefixo por dispositivo + sequência local.
Formato: `{DEVICE_PREFIX}-{YYYY}-{SEQ6}` → ex.: `SED-A-2025-000123`.
- `DEVICE_PREFIX` é atribuído pela cloud no momento da activação (ex.: `SED-A`, `SED-B`, `TES-A`).
- `SEQ6` incrementa localmente em SQLite dentro da transacção de emissão.
- Servidor valida unicidade e rejeita colisões (impossíveis com prefixo distinto, mas defensivo).
- Recibo inclui `device_id` no rodapé, para auditoria.

**Fase B (quando existir mais de uma instalação por função):** blocos
reservados. Desk pede à cloud `POST /receipts/reserve-block` devolvendo
`[start, end]` e guarda localmente. Cada recibo consome do bloco. Se o
bloco esgotar offline, a emissão bloqueia até haver rede. Comportamento
configurável por escola.

**Fase C (futuro):** Local Sync Hub na LAN coordena numeração entre
instalações locais sem depender da internet. O ADR 0005 reserva espaço
para esta evolução: a tabela `receipt_sequences` já tem `hub_id` opcional.

### 5.8 Tombstones

- `deleted_at TIMESTAMPTZ NULL` em todas as tabelas tenant-scoped.
- Índices parciais `WHERE deleted_at IS NULL` para queries de operação.
- Retenção de tombstones: **2 anos** (mínimo) após o qual podem ser
  arquivados. Justificação: licenças anuais + folga para reconciliação.
- Sync propaga tombstones como qualquer outro delta (campo `deleted_at`).
- Desk ao receber tombstone localmente para a entidade, marca-a como
  eliminada; não remove fisicamente até retenção expirar.

### 5.9 Registo do dispositivo

- No primeiro arranque, Desk gera `device_id` (UUID v4) e persiste em
  SQLite (`app_meta`).
- Activação da licença regista o dispositivo na cloud (`devices`),
  associa `school_id`, `device_name`, `device_prefix` e chave pública
  opcional (futuro mTLS).
- Cada push inclui `device_id` no JWT e no header `X-Device-Id`. A API
  rejeita pushes de dispositivos suspensos.
- Transferência de licença para outro dispositivo passa por
  `POST /licensing/devices/:id/transfer` (Fase 8).

### 5.10 Estrutura das tabelas de sync (SQLite e PostgreSQL)

`outbox_events` (desktop):

- `event_id` UUID PK
- `idempotency_key` UUID UNIQUE
- `payload_hash` TEXT
- `entity_type` TEXT
- `entity_id` UUID
- `operation` TEXT (`insert` | `update` | `soft_delete` | `append`)
- `payload` TEXT (JSON canónico)
- `created_at` TIMESTAMPTZ
- `status` TEXT (`pending` | `pushing` | `synced` | `failed_retry` | `failed_permanent` | `conflict`)
- `attempts` INTEGER DEFAULT 0
- `last_error` TEXT NULL
- `next_retry_at` TIMESTAMPTZ NULL

`inbox_events` (desktop e cloud):

- `event_id` UUID PK
- `idempotency_key` UUID
- `device_id` UUID
- `entity_type` TEXT
- `entity_id` UUID
- `payload_hash` TEXT
- `received_at` TIMESTAMPTZ
- `applied_at` TIMESTAMPTZ NULL
- `status` TEXT (`applied` | `conflict` | `rejected`)
- `reason` TEXT NULL

`sync_conflicts`:

- `id` UUID PK
- `school_id` UUID
- `device_id` UUID
- `entity_type` TEXT
- `entity_id` UUID
- `local_payload` TEXT
- `remote_payload` TEXT
- `policy` TEXT
- `resolution` TEXT NULL (`kept_local` | `kept_remote` | `merged` | `pending`)
- `resolved_by` UUID NULL
- `resolved_at` TIMESTAMPTZ NULL
- `created_at` TIMESTAMPTZ

`sync_cursors`:

- `device_id` UUID
- `stream` TEXT
- PK composta (`device_id`, `stream`)
- `cursor_updated_at` TIMESTAMPTZ
- `cursor_id` UUID
- `last_synced_at` TIMESTAMPTZ

### 5.11 Endpoints de sync (contratos)

- `POST /v1/sync/push` → batch de eventos do Desk.
- `GET /v1/sync/pull` → deltas por stream, cursor composto.
- `POST /v1/sync/ack` → opcional, para confirmação de aplicação de deltas (fase 2).
- `GET /v1/sync/state` → estado global do dispositivo (última sincronização, pendências).

## Consequências

- Positivas: Desk opera 100 % offline; numeração estável; dinheiro e notas com histórico íntegro; conflitos raros e sempre auditáveis.
- Negativas: complexidade real no motor de sync; exige testes de cenários (duplo pagamento, recibo emitido em 2 dispositivos, nota revista offline). Mitigação: suite de testes de integração dedicada em `server/edunexa_api/tests/sync` e testes no `packages/edunexa_sync` com dois "desks" simulados.
- Necessidade de UI dedicada a conflitos (Fase 6).

## Alternativas consideradas

1. **Online-only** — rejeitada: inviável em Pemba.
2. **Replicação bidireccional PostgreSQL ↔ SQLite (SymmetricDS, ElectricSQL)** — rejeitada: complexidade operacional alta, pouca maturidade para multi-tenant com RLS, mais difícil de auditar conflitos de domínio (dinheiro, notas).
3. **CRDT completo** — rejeitada para v1: overhead conceptual elevado; o domínio não é colaborativo em tempo real como um editor de texto. Append-only + versionamento cobre 95 % dos casos.
4. **Last-Write-Wins em tudo** — rejeitada: corrompe dinheiro e notas.