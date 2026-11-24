# ADR 0006 — Multi-tenancy por `school_id` com Row-Level Security

- **Estado:** Aceite
- **Data:** 2025-11-23
- **Decisores:** Adamgy Adamo Tembe
- **Relacionado:** ADR 0003 (PostgreSQL), ADR 0005 (offline-first)

## Contexto

Aulynza é SaaS. Uma única base de dados PostgreSQL vai alojar múltiplas
escolas (tenants) no piloto e, progressivamente, dezenas em Pemba e
noutras províncias. Os dados incluem informação de menores, finanças e
notas — qualquer fuga entre tenants é inaceitável do ponto de vista
legal e comercial.

Filtros aplicados apenas na interface ou no repositório são frágeis:
um `WHERE school_id = ?` esquecido numa nova query abre uma brecha.
Precisamos de uma segunda linha de defesa na própria base de dados.

O Desk (SQLite) tem apenas uma escola por instalação. O Portal e a API
são multi-tenant.

## Decisão

### 6.1 Modelo de tenancy

- **Shared database, shared schema** (não schema-per-tenant nem
  database-per-tenant).
- Todas as tabelas tenant-scoped têm coluna `school_id UUID NOT NULL`
  com FK para `schools(id)`.
- Tabelas globais (sem `school_id`): `schools`, `licenses`,
  `license_events`, `plans`, `saas_admins`, `migrations` — lista fechada
  e auditada em §6.5.

Justificação: schema-per-tenant explode com dezenas de escolas (migrations,
backup, monitorização) e database-per-tenant inviabiliza o Render free
tier. Shared schema + RLS é o padrão actual para SaaS multi-tenant em
PostgreSQL e é o mais pragmático para o piloto.

### 6.2 Row-Level Security no PostgreSQL

Activar RLS em **todas** as tabelas tenant-scoped:

```sql
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE students FORCE ROW LEVEL SECURITY;