---
title: Projects
tags:
  - projects
  - portfolio
stage: all
status: not-started
---

# Projects

[[../00-Home|← Home]]

> [!tip] Projects are how you prove you're an AI Engineer
> Every stage has a mini project. These are your portfolio pieces. Build them. Share them. Put them on GitHub.

## Project Roadmap

```mermaid
graph LR
    A[Stage 1\nHello World] --> B[Stage 2\nChatbot]
    B --> C[Stage 3\nDoc Q&A]
    C --> D[Stage 4\nResearch Agent]
    D --> E[Stage 5\nLocal RAG]
    E --> F[Capstone\nAI-Powered App]
```

## Stage Projects

### P1: AI Hello World (Stage 1)
**Goal**: First API call, understand tokens
```
- Call OpenAI or Claude API
- Ask: "Explain what a token is"
- Print response + token count
- Try different temperatures, compare outputs
```

### P2: Personal AI Tutor Chatbot (Stage 2)
**Goal**: Full chatbot with streaming and memory
```
- System prompt: "You are a Flutter-to-AI learning tutor"
- Keeps conversation history
- Streaming responses
- One tool: look up code examples
```

### P3: Document Q&A — Ask Your Notes (Stage 3)
**Goal**: Full RAG pipeline on your own documents
```
- Index your Obsidian vault (or any PDF collection)
- Semantic search over your notes
- Answer questions with source citations
- Hybrid search (dense + sparse)
```

### P4: AI Research Agent (Stage 4)
**Goal**: Multi-step agent with tools and memory
```
- Input: research topic
- Tools: web search, file read/write, calculator
- Output: structured research report
- Saves findings to files
- Cites sources
```

### P5: Fully Local RAG (Stage 5)
**Goal**: Zero API costs, full privacy
```
- Use Ollama (llama3 or mistral)
- Embeddings: nomic-embed-text (free, local)
- Vector DB: Chroma (local)
- No OpenAI/Anthropic calls
- Runs offline
```

## Capstone: AI-Powered Flutter App

> [!example] The Capstone Project
> Build a Flutter app that uses AI. This is where your Flutter skills + new AI skills combine.
>
> **Ideas:**
> - **Smart Journal**: App that analyzes your daily entries, finds patterns, gives insights
> - **Code Review Assistant**: Flutter app that reviews code snippets using Claude
> - **Meeting Summarizer**: Record meetings, transcribe with Whisper, summarize with LLM
> - **Personal Knowledge Base**: Mobile app with RAG over your personal notes
> - **AI Travel Assistant**: Agent that plans trips using multiple tools (from Hello-Agents Ch13)

## Portfolio Tips

> [!tip] Make your projects stand out
> 1. **Write a README** that explains the problem, solution, and what you learned
> 2. **Include a demo** (screenshot, video, or live demo link)
> 3. **Document the architecture** — a diagram goes a long way
> 4. **Show the failures** — what didn't work and why? Interviewers respect this
> 5. **Put it on GitHub** with a clear description

## Project Log

Track your projects here:

| Project | Stage | Status | GitHub Link | Notes |
|---------|-------|--------|-------------|-------|
| AI Hello World | 1 | Not Started | - | - |
| Chatbot | 2 | Not Started | - | - |
| Doc Q&A | 3 | Not Started | - | - |
| Research Agent | 4 | Not Started | - | - |
| Local RAG | 5 | Not Started | - | - |
| Flutter AI App | Capstone | Not Started | - | - |
