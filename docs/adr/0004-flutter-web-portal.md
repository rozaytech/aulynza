# ADR 0004 — Flutter Web para o Aulynza Portal

- **Estado:** Aceite
- **Data:** 2025-11-23
- **Decisores:** Adamgy Adamo Tembe

## Contexto

O Portal do Encarregado serve encarregados e alunos: login, notas, faltas,
propinas, extratos, recibos, comunicados, pré-inscrição. É mobile-first,
usado em Android modesto (Redmi Note 13, 8 GB RAM), com internet instável.
Precisa de partilhar regras de domínio com o Aulynza Desk (que é Flutter).

O developer tem experiência em React, mas o ambiente já inclui Flutter SDK
e o desk inteiro é Flutter/Dart.

## Decisão

**Flutter Web** para o Portal do Encarregado, partilhando com o Desk via
packages Dart:

- `aulynza_core` → entidades de domínio, value objects, enums, validadores,
  regras puras (sem IO).
- `aulynza_models` → DTOs `freezed` + `json_serializable`, mesmos contratos
  REST.
- `aulynza_api_client` → cliente Dio tipado, autenticação, retry, erros.
- `aulynza_ui` → design system (tokens, componentes base, layout).

**Não partilhamos** entre Desk e Portal:
- Camada Drift/SQLite (`aulynza_local_db` só Desk).
- Widgets específicos de janela Windows (drag, menus nativos).
- Componentes Desktop-only (sidebar fixa, densidade de tabela).

O Portal consome **apenas** a API (nunca fala com PostgreSQL directamente).

**Landing page e portfólio** em Vercel continuam a usar React — são
artefactos de marketing, não do produto.

## Consequências

- Positivas: uma linguagem, um modelo mental, regras de negócio num só
  sítio (evita divergência de cálculos entre Desk e Portal). Reutilização
  de DTOs e validadores evita bugs de contrato.
- Negativas: bundle inicial Flutter Web ~2–3 MB (gzip ~800 KB–1.2 MB) é
  maior que React. Mitigação: `--web-renderer canvaskit` com `deferred
  loading` das rotas, build release, CDN (Vercel/Cloudflare).
  Performance em Android modesto: testar com `flutter run --profile -d chrome`
  numa máquina de 8 GB (mesmo alvo de hardware que o developer tem).
- SEO fraco (irrelevante: Portal é autenticado).
- Tempo de primeira carga em Starlink Mini aceitável (< 5 s com cache
  após primeira visita).

## Alternativas consideradas

1. **React (Next.js)** — rejeitada: duplicaria DTOs, validadores e regras
   de cálculo (médias, aprovações, formatação de recibos) em JS/TS.
   Aumentaria risco de divergência de comportamento entre Desk e Portal.
2. **Backend-rendered (EJS/Handlebars)** — rejeitada: UX pobre em mobile,
   sem PWA, sem offline cache.
3. **Flutter Web + React híbrido** — rejeitada: complexidade sem ganho.

## Referências

- Flutter Web performance docs.
- ADR 0002 (monorepo) — packages partilhados.