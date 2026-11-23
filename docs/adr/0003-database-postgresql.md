# ADR 0003 — PostgreSQL como base de dados cloud

- **Estado:** Aceite
- **Data:** 2025-11-23
- **Decisores:** Adamgy Adamo Tembe
- **Substitui:** (nenhum)

## Contexto

Precisamos de uma base de dados cloud para o EduNexa API (multi-tenant,
offline-first, sync delta). Domínios: alunos, matrículas, financeiro,
notas, assiduidade, licenciamento, auditoria. Requisitos duros:

- Transacções ACID sérias (pagamentos, recibos, matrículas).
- Aritmética monetária exacta (nada de `float`).
- Isolamento por `school_id` fiável (não apenas na app).
- Suporte a queries analíticas (dashboard, inadimplência, médias).
- JSONB para payloads de sync/configurações.
- Migrações versionadas e diff-de-schema.
- Custo acessível em produção inicial (Render).

O ambiente anterior do developer usava Turso (SQLite cloud). Isto levanta
a questão de manter Turso ou migrar para PostgreSQL.

## Decisão

**PostgreSQL 16+** como base de dados central (EduNexa Cloud), hospedado
em Render (tier básico no piloto). Tipos críticos:

- **Dinheiro:** `NUMERIC(19,4)` em todas as colunas monetárias. Nunca
  `REAL`/`DOUBLE`/`FLOAT`.
- **IDs:** `UUID` (v7 quando o driver suportar, senão v4 gerado na app).
- **Timestamps:** `TIMESTAMPTZ` sempre.
- **Multi-tenant:** coluna `school_id UUID NOT NULL` em todas as tabelas
  tenant-scoped, com **Row-Level Security (RLS)** adicional em tabelas
  críticas (alunos, financeiro, notas) como segunda linha de defesa.
- **Migrations:** `node-pg-migrate` ou `drizzle-kit` (a decidir em ADR
  separado na Fase 1).
- **Driver:** `postgres` (porsager) — tagged template literals, queries
  parametrizadas (sem interpolação), compatível com Fastify.

**SQLite + Drift** continua a ser a base local do EduNexa Desk
(offline-first). A compatibilidade conceptual dos schemas é mantida:
mesmos UUIDs, mesmos campos lógicos, tipos SQLite equivalentes
(`TEXT` para UUID, `INTEGER` para `NUMERIC` em cêntimos quando aplicável,
ou `TEXT` para `NUMERIC` serializado — decisão em ADR de sync).

## Consequências

- Positivas: ACID real, `NUMERIC` para dinheiro, RLS, JSONB, `pg_dump`
  e ecossistema maduro, Render gerido.
- Negativas: Render Postgres free tier limita a 512 MB — suficiente para
  piloto (1 escola, <2000 alunos), mas obriga a plano pago assim que
  escalar. Mitigação: `pg_dump` automático + arquivar histórico antigo.
- Não temos edge replication como Turso (latência para utilizadores
  distantes). Aceitável: Desk é offline-first; Portal tolera
  latência de 100–300 ms com Starlink Mini.

## Alternativas consideradas

1. **Turso (SQLite cloud)** — rejeitada: sem RLS equivalente, sem
   `NUMERIC` monetário nativo forte, agregações analíticas limitadas,
   transacções cross-shard (LibSQL embedded replicas) complexas para
   um piloto. Boa para leitura edge, não para ERP.
2. **MySQL/MariaDB** — rejeitada: JSONB inferior, RLS inexistente,
   `NUMERIC` menos rigoroso em comparações, menos familiaridade.
3. **Firebase/Firestore** — rejeitada: vendor lock-in extremo, sem
   transacções multi-documento confortáveis, queries limitadas,
   custo imprevisível em leitura.
4. **SQLite na cloud (Litestream + Fly.io)** — rejeitada: single-writer,
   sem RLS, multi-tenant manual.