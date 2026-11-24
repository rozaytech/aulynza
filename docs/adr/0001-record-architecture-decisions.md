# ADR 0001 — Registar decisões arquitecturais

- **Estado:** Aceite
- **Data:** 2025-11-23
- **Decisores:** Adamgy Adamo Tembe

## Contexto

O Aulynza é um produto comercial, multi-componente (Desk, Portal, API,
Cloud DB), offline-first e multi-tenant. Vai evoluir durante meses com
uma única pessoa a tomar decisões estruturais. Sem registo histórico,
perdemos o "porquê" das escolhas e arriscamos reversões silenciosas.

## Decisão

Adoptamos **Architecture Decision Records** (formato Michael Nygard
simplificado), guardados em `docs/adr/`, numerados sequencialmente
(`NNNN-titulo.md`), com estado (`Proposto | Aceite | Substituído | Rejeitado`).

Cada ADR documenta: Contexto, Decisão, Consequências, Alternativas
consideradas. ADRs não são reescritos — quando uma decisão muda, cria-se
um novo ADR que substitui o anterior e actualiza-se o estado do antigo.

## Consequências

- Positivas: histórico auditável, onboarding futuro, defesa técnica
  perante clientes e investidores.
- Negativas: overhead de escrita (~15 min por decisão estrutural).
  Aceitável — só registamos decisões que são difíceis de reverter.

## Alternativas consideradas

1. **Wiki externa** — rejeitada: sai do repo, perde contexto no PR.
2. **Comentários no código** — rejeitada: dispersos, sem visão global.
3. **Sem registo** — rejeitada: risco de decisões sem rasto.

## Referências

- Michael Nygard, *Documenting Architecture Decisions* (2011).
- https://adr.github.io/