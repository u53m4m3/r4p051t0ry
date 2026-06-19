---
title: Master Checklist
tags:
  - checklist
  - progress
---

# Master Checklist

[[../00-Home|← Home]]

> [!tip] How to use this
> This is your single source of truth for progress. Tick items as you complete them. Come back to this page to see how far you've come.

## Stage 0: Python Survival Kit

- [ ] Install Python 3.12+ — verify with `python3 --version`
- [ ] Create and activate a virtual environment
- [ ] Install packages with `pip`
- [ ] Understand Python syntax differences from Dart
- [ ] Write a function with type hints
- [ ] Call an HTTP API with `requests` or `httpx`
- [ ] Parse a JSON response
- [ ] Set up `.env` file for API keys
- [ ] Understand `async/await` in Python

**Done?** → Move to Stage 1

---

## Stage 1: AI Foundations

- [ ] Explain what a token is (not a word, not a character)
- [ ] Understand context window and why it matters
- [ ] Know what temperature does
- [ ] Know the difference: AI Engineer vs ML Engineer vs Researcher
- [ ] Know 3 closed-source models and 3 open-source models
- [ ] Explain embeddings using an analogy
- [ ] Explain RAG in 3 steps (high level)
- [ ] Understand what an AI agent is (vs chatbot)
- [ ] Know what fine-tuning is — and when NOT to use it
- [ ] Understand hallucination and why it's dangerous
- [ ] **Mini Project**: AI Hello World — first API call ✓/✗

**Done?** → Move to Stage 2

---

## Stage 2: AI APIs

- [ ] Get an API key (OpenAI, Anthropic, or Gemini)
- [ ] Send first message and get response
- [ ] Read token usage from response
- [ ] Implement streaming
- [ ] Build a conversation loop with history
- [ ] Handle API errors
- [ ] Write a zero-shot prompt
- [ ] Write a few-shot prompt (3 examples)
- [ ] Use chain-of-thought prompting
- [ ] Write a strong system prompt
- [ ] Get structured JSON output from LLM
- [ ] Use Pydantic for structured output parsing
- [ ] Define a tool and pass it to the API
- [ ] Handle tool_call response and execute function
- [ ] Send tool result back and get final response
- [ ] Build a full agent loop with tools
- [ ] **Mini Project**: Chatbot with tools ✓/✗

**Done?** → Move to Stage 3

---

## Stage 3: RAG

- [ ] Explain RAG and why it beats hallucination
- [ ] Know when to use RAG vs fine-tuning
- [ ] Load a document (PDF, webpage, or text)
- [ ] Add metadata to documents
- [ ] Split documents with fixed-size chunking
- [ ] Split with recursive character splitter
- [ ] Inspect and validate your chunks
- [ ] Generate an embedding for a sentence
- [ ] Understand cosine similarity
- [ ] Store embeddings in Chroma
- [ ] Query Chroma with semantic search
- [ ] Use metadata filters in vector search
- [ ] Build a complete RAG pipeline (4 steps)
- [ ] Implement BM25 sparse retrieval
- [ ] Implement hybrid search
- [ ] Try query rewriting
- [ ] Implement re-ranking
- [ ] Create a golden test set (10+ Q&A pairs)
- [ ] Run RAGAS evaluation
- [ ] **Mini Project**: Document Q&A App ✓/✗

**Done?** → Move to Stage 4

---

## Stage 4: AI Agents

- [ ] Explain agent vs chatbot
- [ ] Know the 4 components: perceive, reason, act, adapt
- [ ] Know the difference: flow-based vs AI-native agents
- [ ] Implement ReAct loop from scratch
- [ ] Implement Plan-and-Solve pattern
- [ ] Implement Reflection pattern
- [ ] Try Dify or Coze (low-code)
- [ ] Build a LangChain agent
- [ ] Build a LangGraph stateful agent
- [ ] Try AutoGen multi-agent
- [ ] Build a minimal agent from scratch
- [ ] Implement sliding window conversation memory
- [ ] Add summarization for long conversations
- [ ] Implement long-term memory with vector DB
- [ ] Build context template (memories + RAG + history)
- [ ] Explain what MCP is
- [ ] Build a simple MCP server with one tool
- [ ] Connect Claude Desktop to your MCP server
- [ ] Build a 2-agent orchestrator + worker system
- [ ] Evaluate your agent on a test set
- [ ] **Mini Project**: Research Agent ✓/✗

**Done?** → Move to Stage 5

---

## Stage 5: Advanced

- [ ] Know when to fine-tune (and when not to)
- [ ] Understand LoRA and QLoRA
- [ ] Fine-tune a model on a small dataset (use Google Colab)
- [ ] Install Ollama and run llama3 locally
- [ ] Call Ollama from Python
- [ ] Build a local RAG with Ollama + Chroma
- [ ] Browse HuggingFace Hub
- [ ] Use `pipeline()` for 3 tasks
- [ ] Understand on-device ML options for Flutter
- [ ] **Project**: Fully local RAG system ✓/✗

**Done?** → Capstone Project

---

## Capstone

- [ ] Choose a project idea
- [ ] Define the problem clearly
- [ ] Design the architecture (diagram!)
- [ ] Build it
- [ ] Test it with real users
- [ ] Write the README
- [ ] Upload to GitHub
- [ ] **Capstone Project**: AI-Powered Flutter App ✓/✗

---

## Bonus Topics (After Capstone)

- [ ] Prompt injection and security
- [ ] AI safety and ethics
- [ ] Production deployment (FastAPI + Docker)
- [ ] Multimodal AI (vision, audio)
- [ ] Knowledge graph RAG
- [ ] Agentic RL basics
- [ ] Benchmark testing for agents

---

> [!success] Progress Counter
> Count your ticks: ___/85 items completed
