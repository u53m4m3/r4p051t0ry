---
title: "Project Cortex"
subtitle: "A Multi-Agent Harness for Cross-Role Knowledge Worker Coordination"
type: fyp-proposal
status: draft
created: 2026-05-16
language: Python
duration: 12 months
ui: CLI-first (Web dashboard optional, M11)
tags:
  - fyp
  - ai-agents
  - rag
  - multi-agent
---

# Project Cortex

> [!abstract] One-liner
> A purpose-built, transparent multi-agent harness that turns scattered project
> communication (meetings, chat, tickets, docs) into persistent answers to three
> questions every coordination role asks: **what's happening, what's next, why
> did we decide this.**

> [!info] Living document
> This is the FYP proposal and master tracking note. Updated continuously across
> the 12-month project. See also: [[01-Lit-Review]], [[02-System-Design]],
> [[03-Eval-Plan]], [[Progress]] (created as the project progresses).

---

## Decisions Locked

| Item | Decision |
|------|----------|
| Persona scope | Cross-role: PM / BA / Tech Lead (3 profiles, hard freeze) |
| Emphasis | Implementation-heavy (~90% engineering, ~10% novelty) |
| Data | Fully synthetic (own scenario generator) |
| Duration | 12 months, ~10 hrs/week |
| Harness | Self-built — **no LangGraph, no AutoGen** |
| UI | CLI-first; Web dashboard only if time allows (M11) |
| Language | **Python** (AI job market + ecosystem) |
| Lit review | Required (~30 papers) |
| User study | Not required |
| Supervisor | Not yet assigned — novelty section may need tuning later |
| Rubric | Not yet received — revisit timeline/deliverables when available |

---

## 1. Problem Statement

Knowledge workers in coordination roles (PM, BA, Tech Lead) spend an estimated
30–40% of their time on **information triage** rather than decision-making:
reconciling fragments scattered across meetings, chat, tickets, and documents
into three persistent questions — *what's happening, what's next, why did we
decide this*.

Existing AI assistants (ChatGPT, Copilot, Notion AI) address this with
**single-turn, single-agent, stateless** interactions. They cannot:

- Maintain project state across sessions
- Decompose ambiguous coordination tasks into sub-tasks
- Track decisions and actions longitudinally
- Adapt their behaviour to role-specific workflows

> [!question] Research Question
> Can a purpose-built multi-agent harness with persistent project memory
> outperform single-agent baselines on cross-role coordination tasks?

---

## 2. Literature Review (areas to cover)

| Area | Anchor papers / systems |
|------|------------------------|
| Agent architectures | ReAct, Reflexion, Voyager, AutoGPT, BabyAGI |
| Multi-agent systems | AutoGen, MetaGPT, ChatDev, CAMEL, Generative Agents (Stanford) |
| Tool use / function calling | Toolformer, Gorilla, MCP protocol |
| RAG | RAG (Lewis 2020), Self-RAG, GraphRAG (Microsoft), HyDE |
| Agent memory | MemGPT, A-MEM, generative-agents memory stream |
| LLM evaluation | AgentBench, ToolBench, LLM-as-Judge (Zheng 2023) |
| Production agent systems | **Claude Code architecture** (primary source — local source code study) |

Target: ~30 papers. Concentrated in M1–M2, updated continuously. Lock at M2.

---

## 3. System Design

### 3.1 Harness Core (primary contribution)

A minimal, transparent agent harness inspired by Claude Code's architecture.
The main loop is hand-written, not delegated to a framework.

```
QueryEngine
├── Main agent loop (LLM call → tool dispatch → result → loop)
├── Tool registry (schema + handler contract)
├── Sub-agent spawning (Task tool, isolated context)
├── Context manager (token budget, compaction)
└── Streaming + interrupt handling
```

### 3.2 Specialist Sub-agents

| Agent | Responsibility | Key tools |
|-------|---------------|-----------|
| Retriever | Hybrid search over project memory | vector_search, kg_query, sql_query |
| Synthesizer | Status / weekly digest generation | retriever, memory_read |
| ActionTracker | Extract & track action items | parse_transcript, ticket_crud |
| DecisionLogger | ADR-style decision capture | memory_write, link_entities |
| PersonaAdapter | Role-specific output formatting | persona_profile_read |

### 3.3 Memory Layer (3-tier)

1. **Episodic** (vector DB, e.g. Qdrant): raw meeting transcripts, messages
2. **Semantic** (SQL): structured entities — people, tickets, decisions, actions
3. **Knowledge graph** (SQLite + edge table, or Kuzu): relationships — decision X
   blocks ticket Y, action A owned by person B

### 3.4 Tool Layer

All synthetic at first — mock APIs for Slack, Jira, GDocs, Calendar.
MCP-compatible so real connectors can drop in later.

### 3.5 Persona Profiles

YAML configs declaring: agent priorities, default tools, output style, alert
rules. Ship 3 profiles: PM, BA, TL.

---

## 4. Synthetic Data Generation

A separate LLM-driven **scenario generator** produces:

- Multi-week fake projects (e.g. "FinTech mobile app launch")
- Slack conversations, Jira tickets, meeting transcripts, Google Docs
- Ground-truth annotations: which actions, which decisions, which blockers

This benchmark is itself a contribution and can be published.

---

## 5. Evaluation Plan

**T1 — Task accuracy (automated):** given synthetic project data + a query
(e.g. "what's blocking the auth feature?"), measure precision/recall against
ground truth. Compare:

- Baseline A: single LLM call with full context
- Baseline B: vanilla RAG (no agents)
- Project Cortex: full system

**T2 — LLM-as-judge (Zheng 2023 protocol):** pairwise comparison of generated
weekly reports, action lists, decision summaries.

**T3 — Longitudinal coherence:** across N sessions, does the system maintain
consistent state? Custom metric.

No human user study — live synthetic-scenario demo to supervisor instead.

---

## 6. Tech Stack

| Layer | Choice | Why |
|-------|--------|-----|
| Language | **Python** | AI ecosystem; job-market alignment |
| LLM | Claude (Anthropic API) primary; OpenAI fallback for comparison | Known ecosystem |
| Vector DB | Qdrant (local) | Open-source, laptop-friendly |
| Graph | Kuzu, or SQLite + edge table | Lightweight |
| CLI framework | Typer + Rich | Modern Python CLI |
| Web (later) | FastAPI + simple React | Standard |
| Testing | pytest + LLM eval harness | — |

---

## 7. Timeline (12 months, ~10 hrs/week)

| Month | Deliverable |
|-------|------------|
| M1 | Lit review draft v1; harness skeleton (loop + 1 tool); env setup |
| M2 | Lit review v2; synthetic data generator v1; single-agent baseline runs |
| M3 | RAG + episodic memory; Retriever sub-agent; PM persona |
| M4 | Semantic memory (SQL) + knowledge graph; entity extraction |
| M5 | Sub-agent delegation end-to-end; ActionTracker |
| M6 | **Mid-FYP milestone**: PM persona fully functional, internal demo |
| M7 | BA + TL personas; DecisionLogger; persona profile system |
| M8 | Evaluation framework T1 + T2; synthetic benchmark v1 |
| M9 | Run experiments; iterate on weak components |
| M10 | T3 longitudinal eval; results analysis |
| M11 | Thesis writing; optional Web dashboard |
| M12 | Final thesis + demo + buffer |

---

## 8. Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Scope creep | Hard freeze on 3 personas; CLI-only until M11 |
| Synthetic data unrealistic | Seed generator with public docs (OSS comms, public RFCs) |
| LLM API cost | Aggressive caching; Haiku for cheap sub-agent calls; budget alerts |
| "Already exists" critique | Novelty = transparent harness + role-adaptive memory, not the use case |
| Lit review never converges | Time-box: 30 papers, lock at M2 |

---

## 9. Novelty Statement

1. **Role-adaptive multi-agent architecture** — persona profiles modulate agent
   priorities, not just prompt wording
2. **Three-tier memory for coordination work** — episodic + semantic + graph,
   with explicit decision/action entities
3. **Open synthetic benchmark** for cross-role coordination tasks (existing
   benchmarks are coding/QA focused)
4. **Transparent harness implementation** suitable as a teaching artifact

---

## Open Items

- [ ] Obtain FYP rubric → revisit timeline & deliverables
- [ ] Get supervisor assigned → tune novelty section to their research interest
- [ ] Lock literature review paper list (M2)
