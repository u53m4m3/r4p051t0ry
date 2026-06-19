---
title: Stage 0-1 — Foundations
tags:
  - foundations
  - python
  - llm-basics
stage: "0-1"
status: not-started
---

# Stage 0-1: Foundations

[[00-Home|← Back to Home]]

> [!abstract] What this stage covers
> Before touching AI APIs, you need two things: (1) survive in Python, (2) understand what an LLM actually is. This stage gets you there fast — leveraging what you already know as a Flutter dev.

## Stage Map

```mermaid
graph TD
    A[Stage 0-1: Foundations] --> B[Python Survival Kit]
    A --> C[How LLMs Work]
    A --> D[Key AI Concepts]
    B --> B1[Syntax basics]
    B --> B2[pip + venv]
    B --> B3[Calling APIs in Python]
    C --> C1[Tokens & context]
    C --> C2[Temperature, top-k, top-p]
    C --> C3[AI Engineer vs ML Engineer]
    D --> D1[Pre-trained models]
    D --> D2[Inference vs Training]
    D --> D3[Open vs Closed source]
```

## Notes in this Stage

- [[01-Python-Survival-Kit|Python Survival Kit]] — Python basics for Dart/JS developers
- [[02-How-LLMs-Work|How LLMs Work]] — Tokens, transformers, context windows
- [[03-Key-Concepts|Key AI Concepts]] — The vocabulary every AI Engineer needs

## Stage Checklist

### Python Survival Kit
- [ ] Install Python 3.12+ and understand `venv`
- [ ] Understand Python syntax vs Dart (types, lists, dicts, loops)
- [ ] Write a function and call it
- [ ] Use `pip` to install a package
- [ ] Call an HTTP API using `requests` or `httpx`
- [ ] Parse JSON response into a Python dict
- [ ] Understand `async/await` in Python

### How LLMs Work
- [ ] Understand what a token is (not a word, not a character)
- [ ] Understand context window (input limit)
- [ ] Know what "inference" means vs "training"
- [ ] Understand what temperature controls
- [ ] Understand top-k and top-p sampling
- [ ] Know the difference: AI Engineer vs ML Engineer vs AI Researcher
- [ ] Understand closed (GPT-4, Claude) vs open (Llama, Mistral) models

### Key Concepts to Know
- [ ] What is a pre-trained model
- [ ] What is fine-tuning (high-level)
- [ ] What are embeddings (high-level)
- [ ] What is RAG (high-level — will deep dive later)
- [ ] What is an AI Agent (high-level)
- [ ] What is a prompt

## Mini Project for this Stage

> [!example] Stage Project: "AI Hello World"
> Write a Python script that:
> 1. Calls an LLM API (OpenAI or Anthropic — free tier)
> 2. Sends a message: "Explain what a token is in 2 sentences"
> 3. Prints the response
> 4. Prints the token count used
>
> This is your equivalent of `print("Hello World")` in AI engineering.

## Estimated Time

> [!info] Time estimate
> - Python Survival Kit: ~1 week (you already know programming logic)
> - LLM Concepts: ~3-4 days
> - Mini Project: ~1 day
> - **Total: ~2 weeks**
