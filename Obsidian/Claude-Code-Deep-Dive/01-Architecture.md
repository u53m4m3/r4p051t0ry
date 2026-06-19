---
title: Ch1 — Architecture
tags:
  - claude-code
  - architecture
  - patterns
---

# Chapter 1: Architecture

[[00-Overview|← Book Overview]]

> [!abstract] The Big Lesson
> Claude Code is not "an LLM with tools bolted on." It's a carefully structured system where every component has a single responsibility. This is what separates a toy from a production AI tool.

## The Core Pipeline

```
User Input
    ↓
CLI Parser (Commander.js)
    ↓
REPL Launcher
    ↓
QueryEngine ← the heart
    ↓        ↙ ↖
LLM API  Tool Execution Loop
    ↓
Terminal UI (React + Ink)
    ↓
User Output
```

**Source file**: `src/main.tsx`, `src/QueryEngine.ts`, `src/replLauncher.tsx`

## The Entrypoint Pattern

```typescript
// src/main.tsx (simplified)
// 1. Fire parallel prefetch BEFORE heavy imports (performance optimization!)
Promise.all([
  prefetchMDMSettings(),
  prefetchKeychain(),
  prefetchAPIConnection(),
])

// 2. Then do heavy imports
import { QueryEngine } from './QueryEngine.js'
import { REPL } from './screens/REPL.js'

// 3. Parse CLI args
const program = new Command()
program.action(async (options) => {
  // 4. Initialize React/Ink renderer
  render(<REPL options={options} />)
})
```

> [!important] AI Engineering Lesson #1: Prefetch before blocking
> Claude Code fires off async "warm-up" calls (MDM, Keychain, API connection) *before* loading heavy modules. Your AI app should do the same — start embedding model warm-up, auth checks, and connection pools before they're needed.

## Separation of Concerns

Claude Code has clear layers:

```mermaid
graph TD
    A[Presentation Layer\nReact + Ink Components\n~140 components] --> B
    B[Business Logic\nQueryEngine, Tool System\nCommand System] --> C
    C[Service Layer\nMCP, API, Auth, Analytics\nCost Tracking] --> D
    D[Infrastructure\nBun Runtime, File System\nOS, Network]
```

Each layer knows nothing about layers above it. The QueryEngine doesn't know how its output is rendered. Tools don't know about the REPL.

> [!important] AI Engineering Lesson #2: Layer your AI app
> ```
> UI Layer      → how results are shown (could be CLI, web, mobile)
> Agent Layer   → LLM call loop, tool orchestration
> Tool Layer    → individual capabilities (file, web, code execution)
> Service Layer → external APIs, auth, cost tracking
> ```
> This is why Claude Code can have both a CLI *and* an IDE bridge without rewriting logic.

## React + Ink: Terminal UI with React

The entire terminal UI is built with React components — just rendered to a terminal instead of a browser.

```typescript
// src/components/REPL.tsx (simplified)
function REPL() {
  const [messages, setMessages] = useState<Message[]>([])

  return (
    <Box flexDirection="column">
      {messages.map(msg => <MessageComponent key={msg.id} message={msg} />)}
      <InputBox onSubmit={handleSubmit} />
    </Box>
  )
}
```

> [!info] Why React for a terminal?
> React's model (declarative UI, state → render) works just as well for terminal output as for web pages. Benefits:
> - Component reuse
> - State management (useState, useContext)
> - Streaming output: just update state as tokens arrive
> - Same patterns Flutter devs know from state management

**As a Flutter dev**: Ink is to terminals what Flutter is to mobile. Same declarative pattern, different renderer. You already understand this mental model.

## Startup Sequence

```mermaid
sequenceDiagram
    User->>CLI: claude
    CLI->>CLI: Prefetch (parallel): MDM, Keychain, API
    CLI->>CLI: Parse args
    CLI->>Init: init.ts: Config, Auth, Telemetry, Feature Flags
    Init->>MCP: Connect configured MCP servers
    Init->>REPL: Render REPL screen
    REPL->>User: Ready for input
```

## Three Entrypoints

Claude Code has 3 ways to start:

| Entrypoint | File | Use Case |
|-----------|------|---------|
| CLI mode | `src/entrypoints/cli.tsx` | Normal interactive use |
| MCP server mode | `src/entrypoints/mcp.ts` | Claude Code as an MCP server (other AI can use it) |
| Agent SDK | `src/entrypoints/sdk/` | Programmatic embedding in apps |

> [!important] AI Engineering Lesson #3: Build with multiple entrypoints in mind
> Claude Code is designed so the same core engine can be used as a CLI, as an MCP server, or as a library. Design your AI tools the same way — decouple the core logic from the interface.

## Feature Flags for Dead Code Elimination

```typescript
import { feature } from 'bun:bundle'

// Voice mode: code is completely STRIPPED if flag is off at build time
if (feature('VOICE_MODE')) {
  const voiceCommand = require('./commands/voice/index.js')
}

// Active flags in production: PROACTIVE, BRIDGE_MODE, COORDINATOR_MODE
```

| Flag | Feature |
|------|---------|
| `PROACTIVE` | Agent acts autonomously |
| `BRIDGE_MODE` | IDE integration |
| `COORDINATOR_MODE` | Multi-agent |
| `VOICE_MODE` | Voice I/O |
| `DAEMON` | Background service |

> [!important] AI Engineering Lesson #4: Gate experimental features
> Use feature flags to ship experimental AI capabilities without affecting stable ones. Same concept as A/B testing in Flutter — but for entire subsystems.

## Key Takeaways

1. **Pipeline pattern**: Input → Engine → Tool Loop → Output. Every AI tool follows this.
2. **Separate layers**: UI, Logic, Services, Infrastructure. Don't mix them.
3. **Prefetch aggressively**: Fire async warm-ups early.
4. **Multiple entrypoints**: CLI, API, SDK, MCP server — same core.
5. **Feature flags**: Gate new AI capabilities behind flags.

## Files to Read

- `src/main.tsx` — Startup sequence and CLI parsing
- `src/entrypoints/cli.tsx` — CLI session orchestration
- `src/replLauncher.tsx` — REPL initialization
- `docs/architecture.md` — Full architecture documentation

## Next

[[02-Tool-System|Chapter 2: The Tool System →]]
