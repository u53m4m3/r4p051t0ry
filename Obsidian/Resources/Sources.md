---
title: Sources & References
tags:
  - resources
  - references
---

# Sources & References

[[../00-Home|← Home]]

## Primary Sources

### 1. AI Engineer Roadmap
- **URL**: [roadmap.sh/ai-engineer](https://roadmap.sh/ai-engineer)
- **GitHub**: [kamranahmedse/developer-roadmap](https://github.com/kamranahmedse/developer-roadmap/tree/master/src/data/roadmaps/ai-engineer)
- **What it covers**: Complete topic map — LLMs, APIs, embeddings, RAG, agents, MCP, multimodal, HuggingFace, fine-tuning, local models, security
- **How to use**: Use as a checklist. Every topic in the roadmap has a corresponding note in our vault.

### 2. All-in-RAG
- **URL**: [datawhalechina.github.io/all-in-rag](https://datawhalechina.github.io/all-in-rag/#/)
- **GitHub**: [datawhalechina/all-in-rag](https://github.com/datawhalechina/all-in-rag)
- **What it covers**: RAG from basics to production — data loading, chunking, embeddings, vector DBs, hybrid search, query optimization, evaluation, projects
- **Language**: Chinese (but code examples are universal)
- **How to use**: Follow chapters 1-9 in order. Read with [[../03-RAG/00-Overview|Stage 3 notes]].

### 3. Hello-Agents
- **URL**: [hello-agents.datawhale.cc](https://hello-agents.datawhale.cc/#/)
- **GitHub**: [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents)
- **What it covers**: AI Agents from theory to production — ReAct, frameworks, memory, MCP, multi-agents, Agentic RL, evaluation, projects
- **Language**: Chinese (but code examples are universal)
- **How to use**: Follow chapters 1-16 in order. Read with [[../04-Agents/00-Overview|Stage 4 notes]].

### 4. Claude Code Source (Deep Dive)
- **Path**: `/Users/home/Documents/Ai/claude-code-source-code-full-main`
- **What it covers**: Real-world AI engineering patterns from an actual production AI tool
- **How to use**: See [[../Claude-Code-Deep-Dive/00-Overview|Claude Code Book]] (Track 2)

## Additional Recommended Resources

### APIs & SDKs
- [OpenAI Docs](https://platform.openai.com/docs) — Complete API reference
- [Anthropic Docs](https://docs.anthropic.com) — Claude API
- [Google AI Studio](https://aistudio.google.com) — Gemini API

### Frameworks
- [LangChain Docs](https://python.langchain.com) — Most used AI framework
- [LangGraph Docs](https://langchain-ai.github.io/langgraph/) — Stateful agents
- [LlamaIndex Docs](https://docs.llamaindex.ai) — RAG-focused framework

### Vector Databases
- [Chroma Docs](https://docs.trychroma.com) — Local dev
- [Qdrant Docs](https://qdrant.tech/documentation/) — Production
- [Pinecone Docs](https://docs.pinecone.io) — Managed cloud

### Local Models
- [Ollama](https://ollama.ai) — Run models locally
- [HuggingFace](https://huggingface.co) — Model hub

### MCP
- [MCP Spec](https://modelcontextprotocol.io) — Official spec
- [MCP Servers List](https://github.com/modelcontextprotocol/servers) — Official server examples

## Roadmap.sh Topic Coverage

All topics from the AI Engineer roadmap, mapped to our vault:

| Topic | Our Note |
|-------|---------|
| What is an AI Engineer | [[../01-Foundations/03-Key-Concepts]] |
| How LLMs work | [[../01-Foundations/02-How-LLMs-Work]] |
| Tokens | [[../01-Foundations/02-How-LLMs-Work#Tokens]] |
| Temperature, top-k, top-p | [[../01-Foundations/02-How-LLMs-Work#Generation-Parameters]] |
| OpenAI API | [[../02-AI-APIs/01-First-API-Call]] |
| Anthropic Claude | [[../02-AI-APIs/01-First-API-Call]] |
| Prompt Engineering | [[../02-AI-APIs/02-Prompt-Engineering]] |
| Function Calling | [[../02-AI-APIs/03-Function-Calling]] |
| Structured Output | [[../02-AI-APIs/02-Prompt-Engineering#Structured-Output]] |
| Streaming | [[../02-AI-APIs/01-First-API-Call]] |
| Embeddings | [[../03-RAG/03-Embeddings]] |
| Vector Databases | [[../03-RAG/03-Embeddings#Vector-Databases]] |
| RAG | [[../03-RAG/01-RAG-Intro]] |
| Chunking | [[../03-RAG/02-Data-Preparation]] |
| Hybrid Search | [[../03-RAG/04-Retrieval-Optimization]] |
| AI Agents | [[../04-Agents/01-Agent-Basics]] |
| ReAct | [[../04-Agents/02-ReAct-Pattern]] |
| LangChain | [[../04-Agents/03-Frameworks]] |
| LangGraph | [[../04-Agents/03-Frameworks]] |
| AutoGen | [[../04-Agents/06-Multi-Agents]] |
| Memory | [[../04-Agents/04-Memory-Context]] |
| MCP | [[../04-Agents/05-MCP-Protocol]] |
| Multi-Agents | [[../04-Agents/06-Multi-Agents]] |
| Fine-Tuning | [[../05-Advanced/00-Overview]] |
| Ollama | [[../05-Advanced/00-Overview]] |
| HuggingFace | [[../05-Advanced/00-Overview]] |
| Edge AI | [[../05-Advanced/00-Overview]] |
