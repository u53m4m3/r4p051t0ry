---
title: Claude Code Deep Dive — Book Overview
tags:
  - claude-code
  - source-code
  - ai-engineering
  - book
aliases:
  - Claude Code Book
---

# Claude Code Deep Dive

*Reading the Source Code of a Real AI Tool — An AI Engineer's Perspective*

[[../00-Home|← Home]]

> [!quote] Why read Claude Code's source?
> Claude Code is a real, production AI engineering system — 512,000+ lines of TypeScript powering Anthropic's official CLI. Reading it is like getting a masterclass in how to actually build AI-powered tools. No tutorial covers what you'll learn here.

> [!warning] Note on Source
> This source code was exposed via published source maps on March 31, 2026. Located at `/Users/home/Documents/Ai/claude-code-source-code-full-main`. Study it for learning patterns — it's one of the best real-world AI engineering references available.

## What You'll Learn from This Book

Reading Claude Code teaches you things no tutorial does:
1. How production AI tools are actually architected
2. How to build a real tool system (not toy examples)
3. How LLM call loops work under the hood (streaming, retry, token counting)
4. How context and memory are managed at scale
5. How MCP is used in production (both client and server)
6. How permissions and security are handled
7. How to build multi-agent systems that work
8. Production patterns: feature flags, testing, cost tracking

## Book Structure

```mermaid
graph TD
    A[Claude Code Deep Dive] --> B[Part I\nArchitecture]
    A --> C[Part II\nTool System]
    A --> D[Part III\nQuery Engine]
    A --> E[Part IV\nContext & Memory]
    A --> F[Part V\nMCP Integration]
    A --> G[Part VI\nSecurity & Permissions]
    A --> H[Part VII\nProduction Patterns]
```

## Chapters

| Chapter | Topic | Key Lesson |
|---------|-------|-----------|
| [[01-Architecture|Ch1: Architecture]] | How the whole system is structured | Pipeline model, clean separation |
| [[02-Tool-System|Ch2: Tool System]] | The heart of any AI agent | Schema → Permission → Execute → Render |
| [[03-Query-Engine|Ch3: Query Engine]] | The LLM call loop | Streaming, tool loops, retries |
| [[04-Context-Memory|Ch4: Context & Memory]] | How Claude remembers | CLAUDE.md hierarchy, context compression |
| [[05-MCP-Integration|Ch5: MCP Integration]] | Claude as both client and server | Dynamic tool discovery |
| [[06-Security-Permissions|Ch6: Security & Permissions]] | Every action is gated | Permission modes, wildcard rules |
| [[07-Production-Patterns|Ch7: Production Patterns]] | How production systems work | Feature flags, cost tracking, testing |

## The Source Directory

```
claude-code-source-code-full-main/
├── src/
│   ├── main.tsx              ← Entrypoint
│   ├── QueryEngine.ts        ← LLM call loop (~46K lines!)
│   ├── Tool.ts               ← Base tool definition
│   ├── tools.ts              ← Tool registry
│   ├── commands.ts           ← Slash command registry
│   ├── tools/                ← 40+ individual tools
│   ├── commands/             ← 85 slash commands
│   ├── services/             ← MCP, API, auth, analytics
│   ├── state/                ← App state management
│   ├── components/           ← React+Ink UI components (~140)
│   ├── hooks/                ← React hooks (~80)
│   ├── skills/               ← Built-in skills
│   ├── memdir/               ← Memory system
│   └── coordinator/          ← Multi-agent coordinator
├── docs/
│   ├── architecture.md       ← System architecture
│   ├── tools.md              ← All 40 tools
│   ├── commands.md           ← All 85 commands
│   └── subsystems.md         ← Bridge, MCP, permissions, etc.
└── prompts/                  ← 16-step build guide
```

## Tech Stack (What You Should Learn)

| Technology | Why Claude Code Uses It | Learn It? |
|-----------|------------------------|-----------|
| **TypeScript** | Type safety for large codebase | Yes — essential |
| **Bun** | Fast runtime, bundling, native TS | Yes — emerging standard |
| **React + Ink** | Terminal UI with React patterns | Interesting — unique approach |
| **Zod** | Runtime schema validation | Yes — crucial for AI apps |
| **MCP SDK** | Standard tool protocol | Yes — the future of AI tools |
| **Anthropic SDK** | Claude API client | Yes — you'll use this |
| **GrowthBook** | Feature flags | Know it exists |
| **OpenTelemetry** | Distributed tracing | Know it exists |

## How to Use This Book

> [!tip] Reading strategy
> 1. Read chapters in order — architecture first, then drill into specifics
> 2. For each concept, find the actual file in the source and read it
> 3. Try to re-implement the pattern in a small Python/TS project
> 4. The prompts in `/prompts/` are a build guide — fascinating to read

**File references**: When a chapter mentions `src/QueryEngine.ts`, go read that file.
