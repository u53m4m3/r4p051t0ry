---
title: Ch3 — The Query Engine
tags:
  - claude-code
  - query-engine
  - streaming
  - tool-loop
---

# Chapter 3: The Query Engine

[[00-Overview|← Book Overview]] | [[02-Tool-System|← Ch2]]

> [!abstract] The Big Lesson
> The QueryEngine is Claude Code's heart. It's the LLM call loop — and at ~46,000 lines, it handles every edge case of production AI: streaming, tool loops, retries, token counting, thinking mode, and context management. This chapter extracts the patterns you need.

## The QueryEngine Responsibility

```typescript
// src/QueryEngine.ts — what it manages:
class QueryEngine {
  // 1. Streaming: tokens arrive one by one, render in real time
  // 2. Tool call loops: LLM calls tool → execute → feed result back → repeat
  // 3. Thinking mode: extended reasoning with budget
  // 4. Retry logic: automatic backoff for rate limits and errors
  // 5. Token counting: track cost per conversation turn
  // 6. Context management: window limits, compression
  // 7. Multi-turn: maintains conversation state
}
```

## The Tool Call Loop

This is the core pattern. Understand it deeply.

```mermaid
sequenceDiagram
    participant App
    participant LLM
    participant Tool

    App->>LLM: messages + tool definitions
    LLM->>App: response with tool_calls
    loop Tool Execution
        App->>Tool: execute(args)
        Tool->>App: result
        App->>LLM: append tool result to messages
        LLM->>App: next response (more tools OR final answer)
    end
    App->>User: final answer
```

```typescript
// Simplified version of Claude Code's query loop
async function queryLoop(
  messages: Message[],
  tools: Tool[],
  onToken: (token: string) => void,
): Promise<Message> {

  while (true) {
    // 1. Call LLM
    const response = await anthropic.messages.create({
      model: 'claude-sonnet-4-6',
      messages,
      tools: tools.map(t => t.toAPIFormat()),
      stream: true,
    })

    // 2. Stream tokens as they arrive
    let fullContent = []
    for await (const chunk of response) {
      if (chunk.type === 'content_block_delta') {
        onToken(chunk.delta.text ?? '')
      }
      fullContent.push(chunk)
    }

    const finalMessage = assembleMessage(fullContent)
    messages.push(finalMessage)

    // 3. Check if done (no tool calls)
    if (!finalMessage.tool_calls?.length) {
      return finalMessage  // Final answer
    }

    // 4. Execute all tool calls
    const toolResults = await Promise.all(
      finalMessage.tool_calls.map(async (tc) => {
        const tool = tools.find(t => t.name === tc.function.name)
        if (!tool) return { id: tc.id, error: 'Tool not found' }

        // Permission check BEFORE execution
        const allowed = await tool.checkPermissions(tc.function.arguments)
        if (!allowed) return { id: tc.id, error: 'Permission denied' }

        // Execute
        const result = await tool.call(tc.function.arguments)
        return { id: tc.id, result }
      })
    )

    // 5. Add tool results to messages and loop again
    messages.push({
      role: 'tool',
      content: toolResults.map(r => ({
        type: 'tool_result',
        tool_use_id: r.id,
        content: JSON.stringify(r.result ?? r.error),
      }))
    })

    // Loop continues → LLM sees tool results and either calls more tools or answers
  }
}
```

> [!important] AI Engineering Lesson #8: The Tool Loop Never Stops Until No Tools Are Called
> The loop continues as long as the LLM returns tool calls. Only when the LLM returns a regular text response (no tool_calls) do you break the loop and return the answer to the user.

## Streaming

```typescript
// Real-time streaming in the QueryEngine
const stream = await anthropic.messages.stream({
  model: 'claude-sonnet-4-6',
  messages,
  tools,
})

// Render tokens as they arrive (React state update)
stream.on('text', (text) => {
  setPartialResponse(prev => prev + text)
})

// Get final message when done
const finalMessage = await stream.finalMessage()
```

> [!important] AI Engineering Lesson #9: Streaming is UX, not just performance
> Streaming tokens as they arrive makes AI feel responsive. A 10-second wait feels unbearable. 10 seconds of streaming text feels engaging. Always stream.

## Retry Logic with Backoff

```typescript
// Simplified retry pattern from QueryEngine
async function callWithRetry<T>(
  fn: () => Promise<T>,
  maxRetries = 3,
  baseDelay = 1000,
): Promise<T> {
  for (let attempt = 0; attempt < maxRetries; attempt++) {
    try {
      return await fn()
    } catch (error) {
      if (isRateLimitError(error) && attempt < maxRetries - 1) {
        const delay = baseDelay * Math.pow(2, attempt)  // Exponential backoff
        console.log(`Rate limited. Waiting ${delay}ms...`)
        await sleep(delay)
        continue
      }
      throw error  // Non-retriable error or max retries reached
    }
  }
  throw new Error('Max retries exceeded')
}
```

> [!important] AI Engineering Lesson #10: Always retry rate limit errors
> Production AI apps get rate limited. Always implement exponential backoff retry for:
> - Rate limit errors (429)
> - Transient network errors
> - Server errors (500, 503)
> Never retry auth errors (401, 403) or bad request errors (400).

## Token Counting and Cost Tracking

```typescript
// src/cost-tracker.ts
class CostTracker {
  private turns: CostTurn[] = []

  recordTurn(usage: TokenUsage, model: string) {
    const cost = calculateCost(usage, model)
    this.turns.push({ usage, cost, timestamp: Date.now() })
  }

  getTotalCost(): number {
    return this.turns.reduce((sum, t) => sum + t.cost, 0)
  }

  getTokensThisSession(): { input: number; output: number } {
    return this.turns.reduce(
      (acc, t) => ({
        input: acc.input + t.usage.input_tokens,
        output: acc.output + t.usage.output_tokens,
      }),
      { input: 0, output: 0 }
    )
  }
}
```

```python
# Python equivalent
class CostTracker:
    PRICES = {
        "claude-sonnet-4-6": {"input": 3.00, "output": 15.00},  # per 1M tokens
        "gpt-4o": {"input": 2.50, "output": 10.00},
    }

    def __init__(self):
        self.turns = []

    def record(self, model: str, input_tokens: int, output_tokens: int):
        price = self.PRICES.get(model, {"input": 0, "output": 0})
        cost = (input_tokens * price["input"] + output_tokens * price["output"]) / 1_000_000
        self.turns.append({"cost": cost, "in": input_tokens, "out": output_tokens})

    @property
    def total_cost(self) -> float:
        return sum(t["cost"] for t in self.turns)

    def report(self):
        total_in = sum(t["in"] for t in self.turns)
        total_out = sum(t["out"] for t in self.turns)
        print(f"Tokens: {total_in:,} in, {total_out:,} out | Cost: ${self.total_cost:.4f}")
```

> [!important] AI Engineering Lesson #11: Track costs from day 1
> Every AI app should track token usage and cost. You'll need it for:
> - Optimizing expensive prompts
> - Setting per-user limits
> - Understanding ROI
> - Debugging unexpectedly high bills

## Thinking Mode

Claude Code supports "extended thinking" — the model reasons extensively before answering.

```typescript
// Thinking mode adds a reasoning_budget parameter
const response = await anthropic.messages.create({
  model: 'claude-sonnet-4-6',
  messages,
  thinking: {
    type: 'enabled',
    budget_tokens: 10000,  // How much thinking budget to allocate
  }
})

// Response contains thinking blocks + final answer
for (const block of response.content) {
  if (block.type === 'thinking') {
    // Internal reasoning — show or hide to user
    console.log('Reasoning:', block.thinking)
  } else if (block.type === 'text') {
    console.log('Answer:', block.text)
  }
}
```

## Context Management

```typescript
// When context is getting full, compress it
if (estimateTokens(messages) > MAX_CONTEXT * 0.8) {
  messages = await compressContext(messages)
}

// Context compression strategy
async function compressContext(messages: Message[]): Promise<Message[]> {
  // Keep system message + last 10 messages
  const systemMsg = messages.find(m => m.role === 'system')
  const recent = messages.slice(-10)

  // Summarize everything in between
  const toSummarize = messages.filter(m =>
    m.role !== 'system' && !recent.includes(m)
  )

  const summary = await summarize(toSummarize)

  return [
    systemMsg,
    { role: 'user', content: `[Previous conversation summary: ${summary}]` },
    ...recent,
  ].filter(Boolean)
}
```

## Key Takeaways

1. **Tool call loop**: Keep looping until no tool_calls in response
2. **Always stream**: Stream tokens for better UX
3. **Retry with backoff**: Rate limits are inevitable in production
4. **Track costs from day 1**: Token costs add up fast
5. **Manage context window**: Compress when approaching limit
6. **Thinking mode**: For complex reasoning tasks, allocate thinking budget

## Files to Read

- `src/QueryEngine.ts` — The core (46K lines — scan, don't read every line)
- `src/cost-tracker.ts` — Cost tracking implementation
- `prompts/09-query-engine.md` — Guide to understanding the QueryEngine

## Next

[[04-Context-Memory|Chapter 4: Context & Memory →]]
