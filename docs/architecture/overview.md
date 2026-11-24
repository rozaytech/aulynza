# Aulynza — Visão Arquitectural (C4 Nível 1: Contexto)

- **Versão:** 1.0
- **Data:** 2025-11-23
- **Estado:** Aceite
- **ADRs relacionados:** 0002 (monorepo), 0003 (PostgreSQL), 0004 (Flutter Web), 0005 (offline-first), 0006 (multi-tenancy)

---

## 1. Objectivo deste documento

Fornecer a visão de contexto do Aulynza: quem usa o sistema, que sistemas
externos interage com ele e como os quatro contentores principais se
relacionam. É o primeiro dos três níveis C4 (Contexto → Contentores →
Componentes). Os níveis 2 e 3 serão criados nas Fases 1 e 2, à medida que
os módulos forem estabilizados.

---

## 2. Actores humanos

| Actor | Onde opera | Necessidades principais |
|-------|------------|--------------------------|
| **Secretaria** | Desk (Windows, LAN) | Matrículas, alunos, encarregados, recibos, pautas, impressão. Precisa de funcionar 8 h/dia com ou sem internet. |
| **Direcção** | Desk + Dashboard | Visão global: alunos, receita, inadimplência, aproveitamento. Aprovar notas. Autorizar descontos. |
| **Contabilidade** | Desk | Cobranças, pagamentos, recibos, estornos, extratos, fecho de caixa. |
| **Professor** | Desk (login próprio) | Lançar notas, assiduidade, observações. Sem acesso a finanças. |
| **Encarregado** | Portal (Android modesto, web) | Consultar notas, faltas, propinas, recibos, comunicados, pré-inscrição. Vários filhos. |
| **Aluno** | Portal | Notas, horário, comunicados (modo leitura). |
| **Administrador SaaS** | Painel de administração (Fase 8) | Gerir escolas, licenças, planos, dispositivos, auditoria, suporte. |

---

## 3. Contentores do sistema

```mermaid
flowchart TB
    subgraph Utilizadores["Utilizadores Humanos"]
        SEC[Secretaria / Direcção / Contab. / Professor]
        ENC[Encarregados / Alunos]
        ADM[Administrador SaaS]
    end

    subgraph Local["Instalação Local da Escola (LAN)"]
        DESK["<b>Aulynza Desk</b><br/>Flutter Windows<br/>SQLite + Drift<br/>Offline-first"]
        PRINT[("Impressora Canon<br/>iR 2530i")]
        DESK -- documentos A4/A5, PDF --> PRINT
    end

    subgraph Cloud["Cloud Aulynza"]
        PORTAL["<b>Aulynza Portal</b><br/>Flutter Web<br/>Vercel"]
        API["<b>Aulynza API</b><br/>Node.js + Fastify<br/>Render<br/>(inclui Licensing)"]
        DB[("<b>Aulynza Cloud DB</b><br/>PostgreSQL 16+<br/>RLS multi-tenant")]
        API --> DB
        PORTAL --> API
    end

    SEC -- HTTPS / REST --> DESK
    ENC -- HTTPS --> PORTAL
    ADM -- HTTPS --> API

    DESK -. sync delta<br/>push/pull HTTPS .-> API

    classDef localBox fill:#E0F2FE,stroke:#0369A1,color:#0C4A6E
    classDef cloudBox fill:#ECFDF5,stroke:#047857,color:#064E3B
    classDef actor fill:#F8FAFC,stroke:#64748B,color:#1E293B
    classDef db fill:#FEF3C7,stroke:#B45309,color:#78350F

    class DESK localBox
    class PORTAL,API cloudBox
    class SEC,ENC,ADM actor
    class DB,PRINT db