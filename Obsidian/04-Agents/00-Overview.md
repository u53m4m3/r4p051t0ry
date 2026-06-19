---
title: Stage 4 — AI Agents
tags:
  - agents
  - multi-agents
  - mcp
  - react
stage: "4"
status: not-started
source: "https://github.com/datawhalechina/hello-agents"
---

# Stage 4: AI Agents

[[../00-Home|← Home]] | [[../03-RAG/00-Overview|← RAG]]

> [!abstract] What this stage covers
> Agents are LLMs that can *act* — they use tools, maintain memory, plan multi-step tasks, and collaborate with other agents. This is the frontier of AI engineering in 2025.

## What Makes an Agent Different?

```mermaid
graph LR
    subgraph Chatbot
        A[User Input] --> B[LLM] --> C[Text Response]
    end

    subgraph Agent
        D[User Goal] --> E[LLM Plans]
        E --> F[Tool 1\nsearch web]
        E --> G[Tool 2\nread file]
        E --> H[Tool 3\nsend email]
        F --> I[LLM Reasons]
        G --> I
        H --> I
        I --> J[Goal Achieved]
    end
```

## Source: Hello-Agents

This stage follows the [Hello-Agents](https://github.com/datawhalechina/hello-agents) curriculum.

| Hello-Agents Chapter | Our Note | Topic |
|---------------------|----------|-------|
| Ch1-3: 基础 | [[01-Agent-Basics]] | Agent definition, history, LLM basics |
| Ch4: 经典范式 | [[02-ReAct-Pattern]] | ReAct, Plan-and-Solve, Reflection |
| Ch5: 低代码平台 | [[02-ReAct-Pattern]] | Coze, Dify, n8n |
| Ch6: 框架开发 | [[03-Frameworks]] | AutoGen, LangGraph, AgentScope |
| Ch7: 构建框架 | [[03-Frameworks]] | Build your own agent framework |
| Ch8: 记忆与检索 | [[04-Memory-Context]] | Memory systems, RAG in agents |
| Ch9: 上下文工程 | [[04-Memory-Context]] | Context engineering |
| Ch10: 通信协议 | [[05-MCP-Protocol]] | MCP, A2A, ANP protocols |
| Ch11: Agentic RL | [[06-Multi-Agents]] | Training with RL (advanced) |
| Ch12: 评估 | [[06-Multi-Agents]] | Agent evaluation |
| Ch13-15: 项目 | [[../06-Projects/00-Project-Ideas]] | Travel assistant, research agent, cyber town |

## Notes in this Stage

- [[01-Agent-Basics|Agent Basics]] — What agents are, history, types
- [[02-ReAct-Pattern|ReAct & Reasoning Patterns]] — How agents think and act
- [[03-Frameworks|Agent Frameworks]] — LangGraph, AutoGen, build your own
- [[04-Memory-Context|Memory & Context Engineering]] — How agents remember things
- [[05-MCP-Protocol|MCP Protocol]] — Standardized tool connectivity
- [[06-Multi-Agents|Multi-Agent Systems]] — Multiple agents collaborating

## Stage Checklist

### Agent Basics
- [ ] Explain what makes an agent different from a chatbot
- [ ] Know the history: symbolic AI → ML → LLM-powered agents
- [ ] Understand the 3 types of agents: reflex, deliberative, learning
- [ ] Know the key components: perception, memory, planning, action

### Reasoning Patterns
- [ ] Implement a ReAct (Reason + Act) loop from scratch
- [ ] Understand Plan-and-Solve pattern
- [ ] Implement basic Reflection (agent critiques its own output)
- [ ] Use a low-code platform (Dify or Coze) to build a simple agent

### Frameworks
- [ ] Build an agent with LangChain AgentExecutor
- [ ] Build a stateful agent with LangGraph
- [ ] Try AutoGen for multi-agent conversations
- [ ] Build a minimal agent framework from scratch (no library)

### Memory & Context
- [ ] Implement short-term memory (conversation history)
- [ ] Implement long-term memory (store to vector DB)
- [ ] Use RAG as an agent's memory system
- [ ] Understand context window management for long conversations

### MCP
- [ ] Understand what MCP is and why it exists
- [ ] Connect an agent to an MCP server
- [ ] Build a simple MCP server exposing a tool
- [ ] Understand A2A protocol basics

### Multi-Agents
- [ ] Build a simple 2-agent system (orchestrator + worker)
- [ ] Implement agent communication
- [ ] Evaluate agent performance on a benchmark task

## Mini Project for this Stage

> [!example] Stage Project: Research Agent
> Build an agent that:
> 1. Takes a research topic as input
> 2. Uses web search tool to find information
> 3. Uses RAG tool to search your document vault
> 4. Synthesizes findings into a structured report
> 5. Saves the report to a file
>
> This is the "AutoResearch" pattern used in production AI tools.

## Estimated Time

> [!info]
> - Agent Basics: ~3 days
> - ReAct Pattern: ~4 days
> - Frameworks: ~1 week
> - Memory & Context: ~4 days
> - MCP Protocol: ~3 days
> - Multi-Agents: ~1 week
> - **Total: ~4 weeks**
