---
title: Ch2 — The Tool System
tags:
  - claude-code
  - tools
  - function-calling
  - patterns
---

# Chapter 2: The Tool System

[[00-Overview|← Book Overview]] | [[01-Architecture|← Ch1]]

> [!abstract] The Big Lesson
> Claude Code's tool system is the most directly applicable pattern for AI engineers. Every tool follows the same contract: schema → permission check → execute → render. This is the template for any real-world agent tool.

## The Tool Contract

Every tool in Claude Code implements this interface:

```typescript
// src/Tool.ts
export interface Tool<TInput, TOutput> {
  name: string
  aliases?: string[]
  description: string

  // 1. SCHEMA: What input does this tool accept?
  inputSchema: ZodSchema<TInput>

  // 2. PERMISSION: Is the user allowed to run this?
  checkPermissions(input: TInput, context: ToolContext): Promise<PermissionResult>

  // 3. EXECUTE: Do the actual work
  call(
    input: TInput,
    context: ToolContext,
    canUseTool: CanUseToolFn,
    parentMessage: Message,
    onProgress: ProgressCallback,
  ): Promise<{ data: TOutput; newMessages?: Message[] }>

  // 4. CONCURRENCY: Can this run in parallel with other tools?
  isConcurrencySafe(input: TInput): boolean

  // 5. READ-ONLY: Does this modify the world?
  isReadOnly(input: TInput): boolean

  // 6. PROMPT: What should the LLM know about this tool?
  prompt(options: PromptOptions): SystemPrompt

  // 7. RENDER: How does invocation appear in terminal?
  renderToolUseMessage(input: TInput, options: RenderOptions): React.ReactNode

  // 8. RENDER: How do results appear in terminal?
  renderToolResultMessage(content: TOutput, ...): React.ReactNode
}
```

> [!important] AI Engineering Lesson #5: The Tool Contract
> Every production tool needs all 8 parts:
> 1. **Schema** (validate input — never trust LLM output directly)
> 2. **Permission** (every action needs authorization)
> 3. **Execute** (the actual logic)
> 4. **Concurrency** (can it run in parallel?)
> 5. **Read-only flag** (destructive vs safe)
> 6. **Prompt contribution** (LLM needs to know HOW to use this tool)
> 7. **UI** (how does the user see invocations?)
> 8. **UI for results** (how are results displayed?)

## Tool Directory Structure

```
src/tools/BashTool/
├── BashTool.ts        ← Main implementation
├── UI.tsx             ← Terminal rendering
├── prompt.ts          ← What to tell the LLM about bash
└── utils.ts           ← Bash-specific helpers
```

Every tool is a **self-contained module**. You can add a new tool without touching anything else.

## Example: BashTool

```typescript
// src/tools/BashTool/BashTool.ts (simplified)
export const BashTool = buildTool({
  name: 'Bash',
  description: 'Runs a shell command',

  // Zod schema — validates input BEFORE execution
  inputSchema: z.object({
    command: z.string().describe('The shell command to run'),
    timeout: z.number().optional().describe('Timeout in ms'),
  }),

  // Permission check — requires user approval for dangerous commands
  async checkPermissions(input, context) {
    if (isDestructiveCommand(input.command)) {
      return {
        result: 'needs-permission',
        message: `Execute: ${input.command}?`,
      }
    }
    return { result: 'allowed' }
  },

  // Actual execution
  async call(input, context, canUseTool, parentMsg, onProgress) {
    const result = await exec(input.command, { timeout: input.timeout })
    return { data: { output: result.stdout, error: result.stderr } }
  },

  isConcurrencySafe: (input) => false, // Bash can't run in parallel by default
  isReadOnly: (input) => isReadOnlyCommand(input.command),
})
```

## Zod Schema Validation

> [!important] AI Engineering Lesson #6: Always validate LLM-provided inputs with Zod
> The LLM generates tool arguments. LLMs can hallucinate arguments. **Never trust them** — always validate with a schema.

```typescript
import { z } from 'zod'

// Define schema
const SearchSchema = z.object({
  query: z.string().min(1).describe('Search query'),
  max_results: z.number().int().min(1).max(50).default(5),
  language: z.enum(['en', 'zh', 'ms']).default('en'),
})

// Validate input (throws if invalid)
const validated = SearchSchema.parse(llmProvidedArgs)

// Or safe parse (returns error instead of throwing)
const result = SearchSchema.safeParse(llmProvidedArgs)
if (!result.success) {
  return { error: result.error.message }
}
```

## The 40 Tools — Categories

```mermaid
mindmap
  root((Tools))
    File System
      FileReadTool
      FileWriteTool
      FileEditTool
      GlobTool
      GrepTool
    Execution
      BashTool
      PowerShellTool
      REPLTool
    Agent/Orchestration
      AgentTool
      SendMessageTool
      TeamCreateTool
      EnterPlanModeTool
    Task Management
      TaskCreateTool
      TaskUpdateTool
      TaskGetTool
      TaskListTool
    Web
      WebFetchTool
      WebSearchTool
    MCP
      MCPTool
      ToolSearchTool
    Integration
      LSPTool
      SkillTool
```

## Tool Registration

```typescript
// src/tools.ts — the central registry
export const ALL_TOOLS: Tool[] = [
  BashTool,
  FileReadTool,
  FileWriteTool,
  FileEditTool,
  GlobTool,
  GrepTool,
  AgentTool,
  WebFetchTool,
  WebSearchTool,
  MCPTool,
  // ... etc
]

// Query Engine discovers tools from this registry
// + dynamically discovers tools from MCP servers
```

## Tool Prompt Contributions

Each tool contributes to the system prompt — telling the LLM how and when to use it.

```typescript
// src/tools/BashTool/prompt.ts (simplified)
export function bashToolPrompt(): string {
  return `
## Bash Tool
Use the Bash tool to run shell commands.

IMPORTANT:
- Prefer non-destructive commands
- Always use the timeout parameter for long-running commands
- Do NOT run rm -rf or other destructive commands without user confirmation
- Chain commands with && for efficiency: cd src && ls
`
}
```

> [!important] AI Engineering Lesson #7: Teach the LLM HOW to use your tools
> Don't just define tool schemas. Include a system prompt section that explains:
> - When to use the tool
> - What NOT to do
> - Common patterns and pitfalls
> - Example invocations

## Concurrency Safety

```typescript
// Tools declare if they can run in parallel
isConcurrencySafe(input: BashInput): boolean {
  // Git commands are safe to run in parallel with read operations
  if (input.command.startsWith('git log') || input.command.startsWith('git status')) {
    return true
  }
  // Most shell commands are NOT safe to run in parallel
  return false
}
```

The Query Engine uses this to decide if multiple tool calls can run simultaneously.

## Build Your Own Tool (Python Pattern)

Translating Claude Code's TypeScript tool contract to Python:

```python
from dataclasses import dataclass
from typing import Any
from pydantic import BaseModel

class ToolResult(BaseModel):
    success: bool
    data: Any
    error: str | None = None

class Tool:
    name: str
    description: str

    def schema(self) -> dict:
        """Return JSON schema for tool input"""
        raise NotImplementedError

    def check_permissions(self, input: dict) -> bool:
        """Return True if action is allowed"""
        return True  # Default: always allowed

    def is_read_only(self, input: dict) -> bool:
        """Return True if tool doesn't modify state"""
        return True

    def is_concurrency_safe(self, input: dict) -> bool:
        """Return True if can run in parallel"""
        return True

    def system_prompt_contribution(self) -> str:
        """Return text to add to system prompt"""
        return ""

    def execute(self, input: dict) -> ToolResult:
        """Execute the tool and return result"""
        raise NotImplementedError

# Example: Web search tool
class WebSearchTool(Tool):
    name = "web_search"
    description = "Search the web for current information"

    def schema(self):
        return {
            "type": "object",
            "properties": {
                "query": {"type": "string", "description": "Search query"},
                "max_results": {"type": "integer", "default": 5}
            },
            "required": ["query"]
        }

    def is_read_only(self, input): return True
    def is_concurrency_safe(self, input): return True

    def system_prompt_contribution(self):
        return "Use web_search to find current information. Always cite sources."

    def execute(self, input):
        # actual search logic
        results = search(input["query"], n=input.get("max_results", 5))
        return ToolResult(success=True, data=results)
```

## Key Takeaways

1. **Every tool has a contract**: schema, permission, execute, render, prompt contribution
2. **Validate with Zod/Pydantic**: Never trust LLM-provided arguments directly
3. **Self-contained modules**: Each tool is independent, easy to add/remove
4. **Teach the LLM to use tools**: System prompt contributions are essential
5. **Declare read-only and concurrency**: This enables safe parallel execution

## Files to Read

- `src/Tool.ts` — Base tool interface
- `src/tools.ts` — Tool registry
- `src/tools/BashTool/BashTool.ts` — Best example to read
- `src/tools/FileReadTool/FileReadTool.ts` — Read-only tool example
- `src/tools/WebSearchTool/` — Web tool example
- `docs/tools.md` — Complete catalog

## Next

[[03-Query-Engine|Chapter 3: The Query Engine →]]
