# Aulynza

**Academic Management System (AMS) SaaS** — sistema integrado de gestão
escolar para instituições privadas de ensino em Moçambique.

- **Código interno:** AMS SaaS
- **Proprietário:** Adamgy Adamo Tembe
- **Mercado inicial:** Pemba, Cabo Delgado, Moçambique
- **Estado:** Fase 0 — Fundação (em desenvolvimento)

---

## Arquitectura (resumo)

| Componente | Tecnologia | Papel |
|------------|------------|-------|
| **Aulynza Desk** | Flutter (Windows) + SQLite/Drift | Operação local offline-first (secretaria, direcção) |
| **Aulynza Portal** | Flutter Web | Encarregados e alunos (mobile-first) |
| **Aulynza API** | Node.js + Fastify + PostgreSQL | Backend central, multi-tenant, sync, licensing |
| **Aulynza Cloud** | PostgreSQL | Base de dados central sincronizada |

Modelo: **monólito modular**, offline-first, multi-tenant por `school_id`,
licenciamento por alunos/módulos/dispositivos/período.

---

## Estrutura do monorepo
