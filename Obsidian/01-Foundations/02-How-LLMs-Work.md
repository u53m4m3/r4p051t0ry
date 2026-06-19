---
title: How LLMs Work
tags:
  - llm
  - foundations
  - tokens
stage: "1"
status: not-started
---

# How LLMs Work

[[00-Overview|← Back to Stage Overview]] | [[01-Python-Survival-Kit|← Python Kit]]

> [!abstract] The Big Picture
> You don't need to build an LLM. You need to *use* one effectively. This note explains just enough internals to make you dangerous — and avoid expensive mistakes.

## What is an LLM?

A **Large Language Model** is a neural network trained on massive amounts of text. It learns to predict the next token given all previous tokens.

```mermaid
graph LR
    A["Input: 'The sky is'"] --> B[LLM]
    B --> C["Prediction: 'blue' (80%)"]
    B --> D["Prediction: 'clear' (15%)"]
    B --> E["Prediction: 'dark' (5%)"]
```

> [!info] Key insight
> An LLM doesn't "understand" in the human sense. It's an extremely sophisticated autocomplete. But it's so good at autocomplete that it appears to reason, explain, and create.

## Tokens — The Currency of LLMs

> [!important] What is a token?
> A token is NOT a word. It's a chunk of characters. Common words are 1 token. Rare words split into multiple tokens.

| Text | Tokens | Count |
|------|--------|-------|
| `Hello` | `Hello` | 1 |
| `Artificial` | `Art`, `ific`, `ial` | 3 |
| `flutter` | `flutter` | 1 |
| `Hello World` | `Hello`, ` World` | 2 |
| `AI Engineer` | `AI`, ` Engineer` | 2 |

**Why tokens matter:**
- You pay per token (input + output)
- Context window = max tokens in + tokens out
- A typical page of text ~= 750 words ~= 1000 tokens

### Context Window
The context window is the LLM's "working memory" — everything it can see at once.

| Model | Context Window |
|-------|---------------|
| GPT-4o | 128,000 tokens (~96,000 words) |
| Claude Sonnet | 200,000 tokens (~150,000 words) |
| Gemini 1.5 Pro | 1,000,000 tokens |
| Llama 3 8B | 8,000 tokens |

> [!warning] Context window trap
> Longer context = slower + more expensive. Don't dump everything in — be selective. This is why RAG exists.

## Generation Parameters

These are the knobs you turn to control how the LLM generates text.

### Temperature
Controls creativity vs predictability.

```
Temperature 0.0  → Always picks the most likely token → Deterministic, repetitive
Temperature 0.7  → Balanced → Good for most tasks
Temperature 1.0  → Very random → Creative but sometimes incoherent
Temperature 2.0  → Chaos → Usually useless
```

> [!example] When to use what temperature
> - Code generation: `0.0–0.2` (you want correct, predictable code)
> - Creative writing: `0.7–1.0`
> - Factual Q&A: `0.0–0.3`
> - Brainstorming: `0.8–1.2`

### Top-K
Limits the number of candidate tokens the model considers.
- `top_k=1` → greedy (always pick the single best token)
- `top_k=50` → consider top 50 tokens, sample from them

### Top-P (Nucleus Sampling)
Considers the smallest set of tokens whose cumulative probability exceeds P.
- `top_p=0.9` → keep tokens until their probabilities sum to 90%, then sample
- More adaptive than top-k

### Repetition Penalty
Discourages the model from repeating the same words/phrases.

> [!tip] In practice
> Usually you only need to adjust **temperature**. Start with `0.7` and tune from there. Leave top-k and top-p at defaults.

## AI Engineer vs ML Engineer vs AI Researcher

```mermaid
graph TD
    A[AI Field] --> B[AI Researcher]
    A --> C[ML Engineer]
    A --> D[AI Engineer]

    B --> B1["Creates new models\nPublishes papers\nNeeds deep math"]
    C --> C1["Trains & fine-tunes models\nML pipelines\nNeeds math + infra"]
    D --> D1["Uses pre-trained models\nBuilds AI apps\nNeeds coding + API skills"]

    style D fill:#27ae60,color:#fff
    style B fill:#e74c3c,color:#fff
    style C fill:#e67e22,color:#fff
```

> [!success] You are here: AI Engineer
> AI Engineers are the most in-demand role right now. You use existing models (GPT-4, Claude, Llama) to build products. No PhD required.

## Open vs Closed Source Models

| | Closed Source | Open Source |
|--|---------------|-------------|
| Examples | GPT-4o, Claude, Gemini | Llama 3, Mistral, Qwen |
| Access | API only | Download & run locally |
| Cost | Pay per token | Free (but compute costs) |
| Privacy | Data sent to provider | Runs on your machine |
| Performance | State of the art | Good, slightly behind |
| Use case | Production apps | Local/private deployments |

## Types of Models

| Type | What it does | Examples |
|------|-------------|---------|
| LLM | Text generation | GPT-4, Claude, Llama |
| Embedding Model | Text → vector | text-embedding-3-small, nomic-embed |
| Image Generation | Text → image | DALL-E 3, Stable Diffusion |
| Vision | Image → text | GPT-4o, Claude 3.5 |
| Speech-to-Text | Audio → text | Whisper |
| Text-to-Speech | Text → audio | TTS-1 |

## Checklist

- [ ] Explain what a token is (not a word)
- [ ] Understand why context window size matters
- [ ] Know what temperature does and when to use high vs low
- [ ] Understand top-k and top-p at a conceptual level
- [ ] Know the difference: AI Engineer vs ML Engineer
- [ ] Know 3 closed-source and 3 open-source LLMs
- [ ] Understand what an embedding model does (high level)

## Next

[[03-Key-Concepts|Key AI Concepts →]]
