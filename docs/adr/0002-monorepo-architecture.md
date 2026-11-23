# ADR 0002 — Monorepo com apps/, packages/, server/, docs/

- **Estado:** Aceite
- **Data:** 2025-11-23
- **Decisores:** Adamgy Adamo Tembe

## Contexto

O EduNexa tem 4 componentes principais (Desk, Portal, API, Cloud DB)
partilhando entidades, validadores, regras de domínio, contratos REST
e enums. Alterações ao modelo `Student`, `Enrollment` ou `Payment` vão
atravessar Desktop + Portal + API em simultâneo. Um único developer
(com possíveis colaboradores futuros) mantém o produto.

## Decisão

**Monorepo único** com a estrutura:
