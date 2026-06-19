---
title: "Project Steward"
subtitle: "A Verification-Driven Multi-Agent Harness for Property Management Workflows"
type: fyp-proposal
status: draft
created: 2026-05-19
language: Python
duration: 12 months (two 6-month phases)
ui: CLI-first (Web dashboard optional, M11)
tags:
  - fyp
  - ai-agents
  - multi-agent
  - rag
  - multimodal
  - agent-reliability
---

# Project Steward

> [!abstract] One-liner
> A multi-agent harness that automates the repetitive, paperwork-heavy workflows
> of a condominium management team — starting with the full **defect-to-repair**
> pipeline — and treats **automated verification** as a first-class research
> problem: when agents cross-check documents and route work, how do errors
> propagate, and can a dedicated verification layer catch them?

> [!info] Living document
> FYP proposal and master tracking note. Updated continuously across the
> 12-month project. See also: [[01-Lit-Review]], [[02-System-Design]],
> [[03-Eval-Plan]], [[CondoBench]], [[Progress]] (created as the project
> progresses).

> [!note] Sibling proposal
> An earlier proposal — [[Project-Cortex]] — explores a different domain
> (cross-role knowledge-worker coordination, self-built harness). Both are kept
> on file; **Project Steward** is the active direction from the 2026-05-19
> brainstorm. Choose one before M1.

---

## Decisions Locked

| Item | Decision |
|------|----------|
| Domain | Condominium property management |
| Primary workflow | **Defect-to-Repair** pipeline (Phase 1, done deep) |
| Phase 2 | Generalize harness → add booking / visitor workflows |
| Data | Fully synthetic + hand-annotated ground truth (**CondoBench**) |
| Duration | 12 months, two 6-month phases, ~10 hrs/week |
| Harness | **LangGraph** for orchestration; verification + eval layers self-written |
| UI | CLI-first; Web dashboard only if time allows (M11) |
| Language | **Python** (AI job-market alignment) |
| Deliverable | Runnable system + quantitative evaluation report |
| Lit review | Required (~30 papers) |
| User study | Not required — synthetic-scenario demo to supervisor |
| Supervisor | Not yet assigned — tune novelty section later |
| Rubric | Not yet received — revisit timeline when available |

---

## 1. Problem Statement

A condominium management team runs on **repetitive, paperwork-heavy, multi-step
coordination work**: handover key collection, defect submission and triage,
facility booking, maintenance-fee reconciliation, visitor verification. Each
task involves form intake, cross-checking against records (SPA, warranty terms,
payment history, ID), routing to the right contractor or staff, and scheduling
— and only *then* does work begin. Staff spend most of their time on
**information triage and verification**, not on decisions.

Existing AI assistants (ChatGPT, Notion AI) address this with **single-turn,
single-agent, stateless** interactions. They cannot decompose a defect report
into triage → verification → routing → scheduling, cannot cross-check a claim
against warranty records, and — critically — give no signal about *when they
are wrong*. In a business process, an unflagged wrong cross-check is worse than
no automation.

> [!question] Research Questions
> **RQ1.** In a multi-agent property workflow, how do errors made by an upstream
> agent (e.g. mis-triage) propagate to downstream agents (routing, scheduling),
> and how much does end-to-end task success degrade?
>
> **RQ2.** Does a dedicated **verification layer** — an agent that cross-checks
> intermediate outputs against records and ground rules — measurably reduce
> end-to-end error, and at what token/latency cost?
>
> **RQ3.** Can the harness designed for the defect workflow be **generalized**
> to other property workflows (booking, visitor) at low incremental cost? What
> does it cost to add a new workflow?

---

## 2. Literature Review (areas to cover)

| Area | Anchor papers / systems |
|------|------------------------|
| Agent architectures | ReAct, Reflexion, Voyager, AutoGPT |
| Multi-agent systems | AutoGen, MetaGPT, ChatDev, CAMEL |
| Orchestration frameworks | LangGraph, OpenAI Agents SDK, CrewAI (compare) |
| Tool use / function calling | Toolformer, Gorilla, MCP protocol |
| RAG | RAG (Lewis 2020), Self-RAG, GraphRAG, HyDE |
| Multimodal grounding | GPT-4V / Claude vision, visual classification for triage |
| Agent reliability & verification | LLM self-verification, CRITIC, chain-of-verification, guardrails |
| Error propagation in pipelines | cascading errors in LLM chains, compounding error analysis |
| LLM evaluation | AgentBench, ToolBench, LLM-as-Judge (Zheng 2023) |
| Production agent systems | **Claude Code architecture** (local source-code study) |

Target: ~30 papers. Concentrated in M1–M2, locked at M2.

---

## 3. System Design

### 3.1 Harness Core

LangGraph supplies the orchestration graph (state, nodes, conditional edges).
The **Orchestrator** receives a resident/staff request, classifies intent, and
delegates to specialist sub-agents. The **Verification layer** and the
**Evaluation harness** are hand-written — these are the project's contributions
and the highest-value parts to understand deeply.

```
Orchestrator (LangGraph state graph)
├── Intent classification → workflow selection
├── Delegation to specialist sub-agents
├── Verification layer (self-written)  ← contribution
│   └── cross-checks each agent's output vs records + ground rules
└── Human-in-the-loop gate (escalate on low confidence)
```

### 3.2 Defect-to-Repair Sub-agents (Phase 1)

| Agent | Responsibility | Key tools |
|-------|---------------|-----------|
| Triage | Classify defect from photo + text; assess severity | vision_classify, defect_taxonomy |
| Verification | Check warranty period, liability ownership, duplicate claims | rag_warranty, sql_query, records_lookup |
| Routing | Assign to correct contractor by trade + availability | contractor_registry, rule_engine |
| Scheduling | Propose repair slots, resolve conflicts | calendar_api, constraint_check |

### 3.3 Memory / Records Layer

1. **Document store** (vector DB, e.g. Qdrant): warranty terms, SPA clauses,
   defect taxonomy — for RAG retrieval.
2. **Structured records** (SQL): units, residents, contractors, defect tickets,
   payment history.
3. Optional lightweight edge table for liability/ownership relationships.

### 3.4 Tool Layer

All synthetic at first — mock APIs for contractor registry, calendar, records.
MCP-compatible so real connectors can drop in later.

### 3.5 Generalizable Framework (Phase 2)

Phase 1's pattern (Orchestrator + typed sub-agents + verification gate) is
abstracted into a **configurable property-workflow framework**. New workflows
(booking, visitor) are added by declaring agents, tools, and verification rules
in config — the incremental cost is *measured* (RQ3).

---

## 4. Synthetic Data — CondoBench

A separate LLM-driven generator produces:

- Defect reports: photo descriptions + resident text, varied severity/trade.
- Supporting documents: SPA extracts, warranty terms, payment records,
  contractor registry — some deliberately containing errors/edge cases.
- **Hand-annotated ground truth**: for ~100+ scenarios, the correct triage
  class, liability decision, contractor, and outcome — annotated by hand.

CondoBench is the **first evaluation benchmark for property-management agent
workflows** and is itself a publishable contribution. It solves the "no real
condo data" problem in an academically defensible way.

---

## 5. Evaluation Plan

**T1 — End-to-end task accuracy (automated):** given a CondoBench scenario,
measure precision/recall against ground truth at each stage and end-to-end.
Compare:

- Baseline A: single LLM call, full context, no agents
- Baseline B: multi-agent pipeline **without** verification layer
- Project Steward: multi-agent pipeline **with** verification layer

**T2 — Error propagation study (RQ1):** inject controlled upstream errors
(forced mis-triage) and measure downstream degradation; quantify how much the
verification layer recovers (RQ2).

**T3 — Cost analysis:** token cost and latency per architecture — verification
adds reliability but costs compute; quantify the trade-off.

**T4 — Generalization (RQ3):** add booking + visitor workflows; measure
incremental dev effort (LOC, config, time) and whether verification rules
transfer.

No human user study — live synthetic-scenario demo to supervisor instead.

---

## 6. Tech Stack

| Layer | Choice | Why |
|-------|--------|-----|
| Language | **Python** | AI ecosystem; job-market alignment |
| Orchestration | **LangGraph** | Production-standard, controllable, strong CV value |
| Verification + Eval | Self-written | Project's core contribution; highest learning depth |
| LLM | Claude (Anthropic API) primary; OpenAI fallback for comparison | — |
| Vision | Claude / GPT-4V for defect photo triage | Multimodal element |
| Vector DB | Qdrant (local) | Open-source, laptop-friendly |
| Records | SQLite | Lightweight |
| CLI framework | Typer + Rich | Modern Python CLI |
| Web (later) | FastAPI + simple React | Standard |
| Testing | pytest + LLM eval harness | — |

---

## 7. Timeline (12 months, two phases, ~10 hrs/week)

### Phase 1 — Defect-to-Repair, done deep (M1–M6)

| Month | Deliverable |
|-------|------------|
| M1 | Lit review v1; LangGraph harness skeleton; env setup |
| M2 | Lit review v2 (locked); CondoBench generator v1; single-agent baseline |
| M3 | Triage agent (multimodal) + RAG document store; Routing agent |
| M4 | Verification layer v1; Scheduling agent; end-to-end pipeline |
| M5 | Evaluation harness T1+T2; CondoBench ground-truth annotation |
| M6 | **Mid-FYP milestone**: defect pipeline fully working + first results; demo |

> [!success] De-risking checkpoint
> At M6 the project is already a complete, defensible FYP. Phase 2 is additive —
> if it slips, the FYP still stands.

### Phase 2 — Generalize the harness (M7–M12)

| Month | Deliverable |
|-------|------------|
| M7 | Abstract Phase-1 pattern into configurable workflow framework |
| M8 | Add booking workflow via config; measure incremental cost (RQ3) |
| M9 | Add visitor workflow; run T4 generalization experiments |
| M10 | Full experiment suite (T1–T4); results analysis |
| M11 | Thesis writing; optional Web dashboard |
| M12 | Final thesis + demo + buffer |

---

## 8. Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Scope creep | Phase 1 frozen to defect workflow; Phase 2 additive only |
| Single workflow too small | Two-phase design: deep first, then generalize (RQ3) |
| Synthetic data unrealistic | Seed generator with public maintenance/ticket datasets |
| LLM API cost | Caching; Haiku for cheap sub-agent calls; budget alerts |
| "Just workflow automation" critique | Novelty = error-propagation study + verification layer, not the use case |
| LangGraph lock-in | Verification/eval layers framework-agnostic; only orchestration is LangGraph |

---

## 9. Novelty Statement

1. **Error-propagation analysis** for a multi-agent business workflow — how
   upstream agent errors cascade, quantified on a controlled benchmark.
2. **Verification layer** as a first-class component — measured reliability gain
   vs token/latency cost.
3. **CondoBench** — first synthetic evaluation benchmark for property-management
   agent workflows (existing benchmarks are coding/QA focused).
4. **Generalizable property-workflow harness** — incremental cost of adding a
   new workflow measured empirically.

---

## Open Items

- [ ] Choose between [[Project-Cortex]] and Project Steward before M1
- [ ] Obtain FYP rubric → revisit timeline & deliverables
- [ ] Get supervisor assigned → tune novelty section to their research interest
- [ ] Lock literature review paper list (M2)
- [ ] Confirm LLM API budget / credits availability
