---
title: Ch7 — Production Patterns
tags:
  - claude-code
  - production
  - testing
  - feature-flags
  - patterns
---

# Chapter 7: Production Patterns

[[00-Overview|← Book Overview]] | [[06-Security-Permissions|← Ch6]]

> [!abstract] The Big Lesson
> The gap between a prototype and a production AI tool is huge. Claude Code shows you exactly what production looks like: feature flags, testing, lazy loading, multi-agent coordination, skill systems, and observability. This chapter is the bridge.

## Skill System — Reusable AI Workflows

Claude Code has a skill system — named, reusable workflows that bundle prompts and tool configs.

```
src/skills/bundled/
├── batch/          ← Batch operations across files
├── claudeApi/      ← Direct API interaction
├── debug/          ← Debugging workflow
├── loop/           ← Iterative refinement
├── remember/       ← Persist to memory
├── simplify/       ← Simplify complex code
├── skillify/       ← Create new skills from workflows
├── stuck/          ← Get unstuck when blocked
└── updateConfig/   ← Modify configuration
```

A skill is essentially a prompt template + tool configuration:

```typescript
// Simplified skill structure
interface Skill {
  name: string
  description: string
  triggerPhrases: string[]  // When to auto-invoke

  systemPromptAddition: string  // Extra context for this skill
  tools: string[]               // Which tools to enable/restrict
  prompt: string                // The skill's prompt template
}

// Example: /simplify skill
const SimplifySkill: Skill = {
  name: 'simplify',
  description: 'Review changed code for quality and efficiency',
  triggerPhrases: ['simplify this', '/simplify'],
  systemPromptAddition: `
When simplifying code:
1. Check for reuse opportunities
2. Identify inefficiencies
3. Suggest minimal changes only
4. Don't change behavior`,
  tools: ['FileReadTool', 'FileEditTool', 'GrepTool'],
  prompt: 'Review the recently changed code and simplify it...',
}
```

> [!important] AI Engineering Lesson #21: Build a Skill System
> Reusable workflows save time and ensure consistency. Instead of typing the same complex prompt repeatedly, `/simplify` or `/debug` invokes a pre-crafted workflow. This is how expert AI users scale their productivity.

## The Command System (85 Slash Commands)

Claude Code has 85 slash commands organized into 3 types:

```typescript
// src/commands.ts
type Command =
  | PromptCommand    // Sends prompt to LLM with specific tools
  | LocalCommand     // Runs in-process, returns text
  | LocalJSXCommand  // Runs in-process, returns React JSX

// Example: /commit command
const commitCommand: PromptCommand = {
  name: 'commit',
  description: 'Create a git commit with AI-generated message',
  type: 'prompt',
  prompt: ({ diff }) => `
Review this git diff and create a conventional commit message:
${diff}

Follow the format: type(scope): description`,
  tools: ['BashTool'],
  prefill: async (context) => ({
    diff: await exec('git diff --staged')
  })
}
```

## Multi-Agent Coordinator

The coordinator orchestrates multiple parallel agents on complex tasks.

```typescript
// src/coordinator/coordinatorMode.ts (simplified)
class MultiAgentCoordinator {
  private agents: Map<AgentId, AgentInstance> = new Map()

  async createTeam(task: string, agentCount: number): Promise<Team> {
    // 1. Decompose task into subtasks
    const subtasks = await this.decompose(task, agentCount)

    // 2. Spawn specialist agents
    const agents = await Promise.all(
      subtasks.map(subtask => this.spawnAgent(subtask))
    )

    // 3. Set up inter-agent messaging
    const team = new Team(agents, this.messageRouter)

    return team
  }

  async runTeam(team: Team): Promise<string> {
    // Agents work in parallel
    const results = await Promise.allSettled(
      team.agents.map(agent => agent.run())
    )

    // Synthesize results
    return this.synthesize(results)
  }
}
```

## Worktree Isolation

For risky operations, Claude Code uses git worktrees to isolate changes:

```typescript
// src/tools/EnterWorktreeTool/
// Creates an isolated git worktree so changes don't affect main branch

async function createWorktree(branch: string): Promise<Worktree> {
  const path = `/tmp/worktree-${Date.now()}`
  await exec(`git worktree add ${path} -b ${branch}`)
  return { path, branch }
}

// Pattern: Enter worktree → Make changes → Review → Merge or discard
```

> [!important] AI Engineering Lesson #22: Isolate Risky Agent Actions
> When an agent makes file changes, use git worktrees (or Docker containers, or a sandbox filesystem). The agent works in an isolated copy. Only apply changes after human review. This is how you make agent actions safe and reversible.

## Feature Flags (Bun-Specific)

```typescript
// Dead code elimination via feature flags
import { feature } from 'bun:bundle'

// Voice mode: completely stripped from production bundle if flag is off
if (feature('VOICE_MODE')) {
  import('./commands/voice/index.js').then(m => {
    registerCommand(m.default)
  })
}

// Result: production bundle doesn't include voice code at all
// → smaller bundle, no performance cost for disabled features
```

**Non-Bun equivalent** (Python/Node.js):
```python
import os

FEATURE_FLAGS = {
    "voice_mode": os.getenv("FEATURE_VOICE_MODE", "false") == "true",
    "multi_agent": os.getenv("FEATURE_MULTI_AGENT", "false") == "true",
    "experimental_rag": os.getenv("FEATURE_RAG_V2", "false") == "true",
}

if FEATURE_FLAGS["voice_mode"]:
    from voice import VoiceCommand
    register_command(VoiceCommand)
```

## Lazy Loading for Performance

```typescript
// Heavy modules are loaded only when first needed
class ServiceRegistry {
  private _telemetry: TelemetryService | null = null
  private _grpc: GRPCService | null = null

  // Telemetry is ~400KB — don't load at startup
  get telemetry(): TelemetryService {
    if (!this._telemetry) {
      // Dynamic import — only loaded when first accessed
      this._telemetry = new TelemetryService()
    }
    return this._telemetry
  }
}
```

> [!important] AI Engineering Lesson #23: Lazy Load Heavy AI Libraries
> `transformers`, `sentence_transformers`, `faiss`, `torch` are large. Don't import them at startup. Load them lazily:
>
> ```python
> _embedding_model = None
>
> def get_embedding_model():
>     global _embedding_model
>     if _embedding_model is None:
>         from sentence_transformers import SentenceTransformer
>         _embedding_model = SentenceTransformer("all-MiniLM-L6-v2")
>     return _embedding_model
> ```

## Testing Strategy

```typescript
// src/ (test files next to source)
// prompts/16-testing.md — testing guide

// 1. Unit tests for tools
describe('BashTool', () => {
  it('should execute safe commands', async () => {
    const result = await BashTool.call({ command: 'echo hello' }, mockContext)
    expect(result.data.output).toBe('hello\n')
  })

  it('should block dangerous commands', async () => {
    const permission = await BashTool.checkPermissions({ command: 'rm -rf /' }, mockContext)
    expect(permission.result).toBe('needs-permission')
    expect(permission.level).toBe('dangerous')
  })
})

// 2. Integration tests for the query loop
describe('QueryEngine', () => {
  it('should complete a tool-using task', async () => {
    const result = await engine.query('What files are in the current directory?')
    expect(result).toContain('src')  // Should have used GlobTool
  })
})

// 3. LLM evaluation (golden dataset)
describe('AI Quality', () => {
  it('should answer coding questions accurately', async () => {
    const qa_pairs = loadGoldenDataset('coding_qa.json')
    const scores = await evaluateResponses(engine, qa_pairs)
    expect(scores.average).toBeGreaterThan(0.8)
  })
})
```

## Observability (GrowthBook + OpenTelemetry)

```typescript
// src/services/analytics/
// Feature flags via GrowthBook
const gb = new GrowthBook({ features: await fetchFeatureFlags() })
if (gb.isOn('new_rag_algorithm')) {
  useNewRAGAlgorithm()
}

// Distributed tracing via OpenTelemetry
const tracer = trace.getTracer('claude-code')
const span = tracer.startSpan('tool.bash.execute')
try {
  const result = await executeBash(command)
  span.setStatus({ code: SpanStatusCode.OK })
  return result
} catch (error) {
  span.setStatus({ code: SpanStatusCode.ERROR, message: error.message })
  throw error
} finally {
  span.end()
}
```

## The 16-Step Build Guide

The `prompts/` directory contains a 16-step guide to rebuild Claude Code from scratch. This is a goldmine for learning AI engineering:

| Step | What You Learn |
|------|---------------|
| 01: Install Bun | Modern JS runtime for AI apps |
| 02: Runtime shims | How to mock build-time flags |
| 03: Build config | Bundling AI apps with esbuild |
| 06: Ink/React terminal | React for non-web UIs |
| 07: Tool system | Complete tool architecture |
| 08: Command system | Slash command pattern |
| 09: QueryEngine | LLM call loop architecture |
| 10: Context & prompts | System prompt composition |
| 11: MCP integration | MCP client/server |
| 16: Testing | AI app testing strategy |

> [!tip] Read these prompts
> Each prompt is a self-contained guide to implementing one subsystem. Even if you never build Claude Code, reading them teaches patterns you'll use everywhere.

## Summary: 23 AI Engineering Lessons

This book extracted 23 lessons from Claude Code:

1. Prefetch before blocking (startup performance)
2. Layer your AI app (separation of concerns)
3. Build with multiple entrypoints in mind
4. Gate experimental features with flags
5. The Tool Contract: schema → permission → execute → render → prompt
6. Validate LLM inputs with Zod/Pydantic
7. Teach the LLM how to use your tools (prompt contributions)
8. Tool loop: keep going until no more tool_calls
9. Always stream — UX matters
10. Retry rate limits with exponential backoff
11. Track costs from day 1
12. File-based persistent memory (CLAUDE.md pattern)
13. Use cheap models for memory extraction
14. Compose system prompts from parts
15. Dynamic tool discovery (ToolSearch pattern)
16. Build tools as MCP servers — use everywhere
17. Always get approval for new MCP servers
18. Granular permission rules (wildcard patterns)
19. Some actions always require confirmation
20. Context isolation against prompt injection
21. Build a skill system for reusable workflows
22. Isolate risky agent actions (worktrees, sandboxes)
23. Lazy load heavy AI libraries

## Files to Read for This Chapter

- `src/skills/bundled/` — Skill implementations
- `src/commands.ts` — Command types
- `src/coordinator/` — Multi-agent coordinator
- `src/tools/EnterWorktreeTool/` — Isolation pattern
- `prompts/` — All 16 build steps
- `docs/commands.md` — Complete command reference

---

> [!success] Book Complete
> You've learned from 512,000 lines of production AI engineering code. These patterns will make every AI project you build stronger, safer, and more maintainable.
>
> [[../00-Home|← Back to Home]] | [[../06-Projects/00-Project-Ideas|Apply it in Projects →]]
