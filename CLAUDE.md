# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Directory Is

This is an AI Engineer learning workspace for a junior level Flutter developer transitioning to AI engineering. It is not a software project — it is a structured study environment.

## Directory Layout

| Path | Purpose |
|------|---------|
| `Obsidian/` | Learning vault (Markdown notes, daily logs, checklists) |
| `claude-code-source-code-full-main/` | Leaked Claude Code TypeScript source (~512K lines) — study reference only |
| `all-in-rag/` | RAG curriculum source (Chinese, Datawhale) |
| `hello-agents-main/` | Agents curriculum source (Chinese, Datawhale) |
| `learn_Materials/` | Supplementary learning materials |
| `Skills/` | Claude Code skill definitions |

## Obsidian Vault

The vault at `Obsidian/` is the primary working area. It is a flat-file Markdown knowledge base — no build step, no dependencies.

- **Home note**: `Obsidian/00-Home.md`
- **Learning stages**: `Obsidian/01-Foundations/` through `Obsidian/05-Advanced/`
- **Claude Code book**: `Obsidian/Claude-Code-Deep-Dive/` (7 chapters extracted from the source)
- **Daily logs**: `Obsidian/Daily-Notes/YYYY-MM-DD.md` — auto-created after study sessions
- **Progress**: `Obsidian/Resources/Progress-Tracker.md` and `Master-Checklist.md`
- **Template**: `Obsidian/Templates/Daily-Note-Template.md`

## Session Workflows

**Teaching**: When the user asks about a topic, use the `learning-path-builder` skill. Can use Flutter/Dart analogies (Dio→httpx, Map→dict, StatefulWidget state→agent memory).

**Session end** — triggered by "session done" / "log today" / "that's enough for today":
1. Ask 3 questions: topics covered, code tried, what's unclear
2. Create `Obsidian/Daily-Notes/YYYY-MM-DD.md` using the template
3. Update `Obsidian/Resources/Progress-Tracker.md` (session log table + stage status)
4. Tick completed items in `Obsidian/Resources/Master-Checklist.md`
5. Use `Write`/`Edit` tools directly — obsidian CLI is not installed

## User Profile

- Flutter mobile developer (Dart, API calls, UI, state management)
- Beginner in Python and backend
- Goal: AI Engineer — APIs, RAG, agents, possibly edge AI
- Preferred analogies: Flutter → Python/AI equivalents

## Source Code Reference (claude-code-source-code-full-main)

TypeScript codebase, runtime Bun, UI React+Ink, protocol MCP. Key entry points:
- `src/QueryEngine.ts` — LLM call loop
- `src/Tool.ts` — tool contract
- `docs/architecture.md`, `docs/tools.md`, `docs/subsystems.md` — pre-written documentation
- `prompts/` — 16-step build guide (good for learning patterns)

## Resources
source:
- https://roadmap.sh/ai-engineer
- https://github.com/datawhalechina/all-in-rag
- https://github.com/datawhalechina/hello-agents
- code from /Users/home/Documents/Ai/claude-code-source-code-full-main

## Rules
Do not make any changes until you have 95% confidence in what you need to build. Ask me follow-up questions until you reach that confidence level.