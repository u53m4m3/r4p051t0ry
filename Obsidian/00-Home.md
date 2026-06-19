---
title: AI Engineer Journey — Home
tags:
  - home
  - dashboard
aliases:
  - Home
  - Dashboard
cssclasses:
  - dashboard
---

# AI Engineer Journey

> [!quote] Why this vault?
> You are a Flutter engineer who knows how to call APIs and build UIs. That's already 30% of the way there. This vault maps your path from mobile dev to AI Engineer — step by step, no fluff.

## Roadmap Overview

```mermaid
graph LR
    A[You Now\nFlutter Dev] --> B[Stage 0\nPython Basics]
    B --> C[Stage 1\nAI Foundations]
    C --> D[Stage 2\nAI APIs]
    D --> E[Stage 3\nRAG]
    E --> F[Stage 4\nAI Agents]
    F --> G[Stage 5\nAdvanced\nEdge AI / SLM]
    G --> H[AI Engineer]

    style A fill:#4a90d9,color:#fff
    style H fill:#27ae60,color:#fff
```

## Your Learning Tracks

| Track | Folder | Source | Status |
|-------|--------|--------|--------|
| [[01-Foundations/00-Overview\|Stage 0-1: Foundations]] | `01-Foundations/` | roadmap.sh | Not Started |
| [[02-AI-APIs/00-Overview\|Stage 2: AI APIs]] | `02-AI-APIs/` | roadmap.sh | Not Started |
| [[03-RAG/00-Overview\|Stage 3: RAG]] | `03-RAG/` | All-in-RAG | Not Started |
| [[04-Agents/00-Overview\|Stage 4: Agents]] | `04-Agents/` | Hello-Agents | Not Started |
| [[05-Advanced/00-Overview\|Stage 5: Advanced]] | `05-Advanced/` | roadmap.sh | Not Started |
| [[06-Projects/00-Project-Ideas\|Projects]] | `06-Projects/` | Self-built | Not Started |

## Quick Links

- [[Resources/Sources|Sources & References]]
- [[Resources/Master-Checklist|Master Checklist]]
- [[Resources/Sources#Roadmap|AI Engineer Roadmap Topics]]
- [[Claude-Code-Deep-Dive/00-Overview|Claude Code Deep Dive Book]]

## Skills You Already Have (Transfer Map)

> [!success] Flutter Dev Advantages
> - **API calls** → You already call REST APIs in Flutter. Python just uses `requests` or `httpx` instead of `Dio`.
> - **JSON handling** → Same concept, Python dicts instead of Dart Maps.
> - **Async/await** → Python has `async/await` too, same idea.
> - **State management** → Agent memory is just state management for AI.
> - **UI + notifications** → Later: build AI-powered Flutter apps with your new skills.

## Learning Philosophy

> [!tip] How to use this vault
> 1. Go through each stage **in order** — they build on each other
> 2. Every note has a **checklist** — tick items as you learn
> 3. Every stage has a **mini project** to solidify learning
> 4. When confused, come back to this Home note for orientation
> 5. Update the `Status` column in the table above as you progress

## Sources

| Source | Link | What it covers |
|--------|------|----------------|
| AI Engineer Roadmap | [roadmap.sh/ai-engineer](https://roadmap.sh/ai-engineer) | Full topic map, 0 to AI Engineer |
| All-in-RAG | [GitHub](https://github.com/datawhalechina/all-in-rag) | RAG deep dive with code |
| Hello-Agents | [GitHub](https://github.com/datawhalechina/hello-agents) | Agents from zero to production |
| Claude Code Source | [[Claude-Code-Deep-Dive/00-Overview\|Claude Code Book]] | Learn AI engineering from a real AI tool |
