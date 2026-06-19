---
title: Agent Basics
tags:
  - agents
  - history
  - foundations
stage: "4"
status: not-started
source: "hello-agents Ch1-3"
---

# Agent Basics

[[00-Overview|← Back to Stage Overview]]

> [!quote] From Hello-Agents
> "We hope this tutorial helps you evolve from a 'user' of large language models into a 'builder' of intelligent agent systems."

## What is an AI Agent?

An AI Agent is a system that:
1. **Perceives** its environment (user input, tool results, memory)
2. **Reasons** about what to do next (via LLM)
3. **Acts** using tools or producing outputs
4. **Learns/Adapts** from results (optional)

```mermaid
graph LR
    A[Environment] -->|Perception| B[Agent]
    B -->|Reasoning| C{Plan}
    C -->|Action| D[Tools / World]
    D -->|Observation| B
    B -->|Response| E[User]
```

> [!info] Key difference from chatbots
> A chatbot waits for your message and responds. An agent has a **goal** and takes **actions** to achieve it, potentially without waiting for you.

## Agent History (Brief)

```mermaid
timeline
    title Evolution of AI Agents
    1950s : Symbolic AI
          : Rule-based expert systems
          : If-then-else chains
    1980s : Planning Systems
          : STRIPS, goal-directed
          : Still hand-coded
    2000s : ML-Based Agents
          : Reinforcement Learning
          : Game-playing AIs (chess, Go)
    2020s : LLM Agents
          : GPT, Claude, Llama
          : General-purpose reasoning
          : Tool use, code execution
    2025  : Agentic AI Era
          : Multi-agent systems
          : Autonomous workflows
          : MCP standardization
```

## Two Types of Agents

### 1. Software Engineering Agents (Flow-based)
- **Examples**: Dify, Coze, n8n
- LLM is used as a backend data processor
- Logic is predefined by you (flowchart-style)
- Predictable, auditable
- Good for: automation, content pipelines

### 2. AI-Native Agents (Reasoning-based)
- LLM drives the decision-making
- Agent decides what to do next dynamically
- More flexible, less predictable
- Good for: research, complex problem solving
- What Hello-Agents focuses on ← **this**

## Agent Components

```mermaid
mindmap
  root((AI Agent))
    Perception
      User messages
      Tool outputs
      Environment state
    Memory
      Short-term\nConversation history
      Long-term\nVector DB / Files
      Episodic\nPast experiences
    Planning
      Goal decomposition
      Step sequencing
      Replanning on failure
    Action
      Tool calling
      Code execution
      File I/O
      API calls
```

## LLM Basics (for Agents)

Understanding this makes you a better agent builder.

### Transformer Architecture (Simplified)

```
Input tokens → Tokenizer → Embeddings → Transformer Blocks → Output probabilities → Generated token
```

The key insight: **attention mechanism** lets the model relate every token to every other token in context. This is why context window size matters.

### Why LLMs Can be Agents
1. **Instruction following**: Can be told to use tools via system prompt
2. **Reasoning**: Can think step-by-step (CoT)
3. **Tool calling**: Can output structured JSON to call functions
4. **Code generation**: Can write and execute code
5. **Self-reflection**: Can evaluate its own outputs

### LLM Limitations Agents Must Handle

| Limitation | Problem | Agent Solution |
|-----------|---------|---------------|
| Context window | Can't remember everything | Long-term memory, summarization |
| No real-time data | Knowledge cutoff | Web search tool |
| Hallucination | Makes up facts | RAG, verification tools |
| Single-step | Can't do long tasks | Multi-step planning loop |
| No persistence | Forgets after conversation | External storage |

## Checklist

- [ ] Explain the 4 components of an agent (perceive, reason, act, adapt)
- [ ] Know the difference between flow-based and AI-native agents
- [ ] Understand why LLMs can be used as agent "brains"
- [ ] Know 3 limitations of LLMs that agent design must solve
- [ ] Read Hello-Agents Chapters 1-3 for deeper context

## Next

[[02-ReAct-Pattern|ReAct & Reasoning Patterns →]]
