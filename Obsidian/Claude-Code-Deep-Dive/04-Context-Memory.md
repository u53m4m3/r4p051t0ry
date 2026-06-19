---
title: Ch4 — Context & Memory
tags:
  - claude-code
  - memory
  - context
  - claude-md
---

# Chapter 4: Context & Memory

[[00-Overview|← Book Overview]] | [[03-Query-Engine|← Ch3]]

> [!abstract] The Big Lesson
> Claude Code's memory system is hierarchical and file-based. It uses CLAUDE.md files at multiple scopes (user, project, team) to persist knowledge. This is a design pattern you can replicate in any AI app.

## Memory Hierarchy

```mermaid
graph TD
    A[Memory Sources] --> B[CLAUDE.md\nProject level\n./CLAUDE.md]
    A --> C[CLAUDE.md\nUser level\n~/.claude/CLAUDE.md]
    A --> D[Extracted Memories\nAuto-extracted from conversations]
    A --> E[Team Memory\nShared team knowledge sync]
    A --> F[Session Memory\nCurrent session only]

    style B fill:#4a90d9,color:#fff
    style C fill:#27ae60,color:#fff
```

## The CLAUDE.md Pattern

This is the most important memory mechanism. It's genius in its simplicity.

```markdown
# CLAUDE.md (in your project root)
This file is automatically included in every conversation about this project.

## Project conventions
- Use TypeScript strict mode
- Always use async/await, never .then()
- Tests go in __tests__/ next to the source file

## Commands
- Build: bun run build
- Test: bun test
- Dev: bun run dev

## Architecture
This project uses a pipeline pattern: Input → QueryEngine → Tool Loop → Output
```

```markdown
# ~/.claude/CLAUDE.md (user-level, applies to all projects)
## My preferences
- Always use Python 3.12+
- Prefer httpx over requests for async
- Use Pydantic for data validation
- Never use print() for debug — use logging

## My context
I'm a Flutter developer learning AI engineering.
When explaining AI concepts, relate them to Flutter/mobile patterns.
```

> [!important] AI Engineering Lesson #12: File-based persistent memory
> Instead of complex database setups for agent memory, Claude Code uses plain markdown files. Benefits:
> - Version controllable (`git` tracks memory changes)
> - Human readable and editable
> - Project-scoped (different memory per project)
> - Zero infrastructure
>
> Implement this in your agents: write to a `MEMORY.md` file, read it at session start.

## Automatic Memory Extraction

Claude Code can automatically extract facts from conversations and save them.

```typescript
// src/services/extractMemories/ (simplified concept)
async function extractMemories(conversation: Message[]): Promise<string[]> {
  const response = await anthropic.messages.create({
    model: 'claude-haiku-4-5',  // cheap, fast model for extraction
    messages: [{
      role: 'user',
      content: `Extract important facts, preferences, and conventions from this conversation.
Format as bullet points suitable for a CLAUDE.md file.

Conversation:
${formatConversation(conversation)}

Extract only:
- User preferences and style choices
- Project conventions and patterns
- Important technical decisions made
- Things the user wants to remember`
    }]
  })

  return parseBulletPoints(response.content[0].text)
}
```

> [!important] AI Engineering Lesson #13: Use a cheap model for memory extraction
> Don't use your best model for memory extraction. Claude Haiku or GPT-4o-mini is fast and cheap enough. Save expensive models for the actual user-facing work.

## Context Window Management

```typescript
// src/services/compact/ — context compression service
class ContextCompactor {
  async shouldCompress(messages: Message[], model: string): boolean {
    const tokens = await estimateTokens(messages)
    const limit = getContextLimit(model)
    return tokens > limit * 0.8  // Compress at 80% full
  }

  async compress(messages: Message[]): Promise<Message[]> {
    // Keep: system message + last 10 messages
    // Summarize: everything in the middle
    const system = messages.filter(m => m.role === 'system')
    const recent = messages.filter(m => m.role !== 'system').slice(-10)
    const old = messages.filter(m => m.role !== 'system').slice(0, -10)

    if (old.length === 0) return messages

    const summary = await this.summarize(old)
    return [
      ...system,
      { role: 'user', content: `[Conversation summary: ${summary}]` },
      ...recent,
    ]
  }

  private async summarize(messages: Message[]): Promise<string> {
    const response = await anthropic.messages.create({
      model: 'claude-haiku-4-5',
      messages: [{
        role: 'user',
        content: `Summarize this conversation concisely, preserving key facts and decisions:\n${formatMessages(messages)}`
      }]
    })
    return response.content[0].text
  }
}
```

## System Prompt Construction

Claude Code builds its system prompt by assembling contributions from multiple sources:

```typescript
// src/utils/systemPromptType.ts + src/context/ (simplified)
async function buildSystemPrompt(context: AppState): Promise<string> {
  const parts = [
    // 1. Core identity and instructions
    CORE_INSTRUCTIONS,

    // 2. User's CLAUDE.md (user preferences)
    await readUserMemory(),

    // 3. Project's CLAUDE.md (project context)
    await readProjectMemory(context.projectRoot),

    // 4. Tool-specific instructions (each tool contributes its own section)
    ...context.activeTools.map(tool => tool.prompt()),

    // 5. Current date/time context
    `Current date: ${new Date().toISOString()}`,

    // 6. Workspace context
    `Working directory: ${context.cwd}`,
  ]

  return parts.filter(Boolean).join('\n\n---\n\n')
}
```

> [!important] AI Engineering Lesson #14: Compose system prompts from parts
> Don't write one monolithic system prompt. Build it by composing sections from:
> - Core identity
> - User preferences (from memory)
> - Task context
> - Tool instructions
> - Current state
>
> This is easier to maintain and test than one giant string.

## Team Memory Sync

```typescript
// src/services/teamMemorySync/ — shared team knowledge
// Team members share conventions via a shared CLAUDE.md
// Synced via a backend service

// Pattern: read team memory at session start
const teamMemory = await fetchTeamMemory(teamId)
// Merge into system prompt
const systemPrompt = [userMemory, teamMemory, projectMemory].join('\n')
```

## Implementing a Memory System (Python)

```python
import os
from pathlib import Path
from openai import OpenAI

client = OpenAI()

class AgentMemory:
    def __init__(self, project_path: str):
        self.project_memory_file = Path(project_path) / "AGENT_MEMORY.md"
        self.user_memory_file = Path.home() / ".config/agent/MEMORY.md"

    def load(self) -> str:
        """Load all memory into a string for system prompt"""
        parts = []

        if self.user_memory_file.exists():
            parts.append(f"## User Preferences\n{self.user_memory_file.read_text()}")

        if self.project_memory_file.exists():
            parts.append(f"## Project Context\n{self.project_memory_file.read_text()}")

        return "\n\n".join(parts)

    def remember(self, fact: str):
        """Append a fact to project memory"""
        with open(self.project_memory_file, "a") as f:
            f.write(f"- {fact}\n")

    async def extract_and_save(self, conversation: list[dict]):
        """Auto-extract important facts from conversation"""
        response = client.chat.completions.create(
            model="gpt-4o-mini",  # cheap model for extraction
            messages=[{
                "role": "user",
                "content": f"""Extract important facts from this conversation as bullet points.
Only extract: preferences, conventions, decisions made, things to remember.
Conversation: {conversation}"""
            }]
        )
        facts = response.choices[0].message.content
        with open(self.project_memory_file, "a") as f:
            f.write(f"\n## Auto-extracted {datetime.now().date()}\n{facts}\n")
```

## Key Takeaways

1. **File-based memory**: CLAUDE.md is simple, powerful, version-controllable
2. **Hierarchical memory**: User > Project > Session — each overrides the next
3. **Auto-extraction**: Use cheap models to extract facts from conversations
4. **Composable system prompts**: Build from parts, not one monolithic string
5. **Compress context early**: At 80% full, summarize old messages
6. **Team memory**: Sync conventions across a team via shared memory files

## Files to Read

- `src/memdir/` — Memory system implementation
- `src/services/extractMemories/` — Auto-extraction logic
- `src/services/compact/` — Context compression
- `src/context/` — Context providers
- `prompts/10-context-and-prompts.md` — Build guide for context system

## Next

[[05-MCP-Integration|Chapter 5: MCP Integration →]]
