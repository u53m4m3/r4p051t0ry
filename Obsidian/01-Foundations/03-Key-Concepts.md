---
title: Key AI Concepts
tags:
  - foundations
  - vocabulary
  - concepts
stage: "1"
status: not-started
---

# Key AI Concepts

[[00-Overview|← Back to Stage Overview]] | [[02-How-LLMs-Work|← How LLMs Work]]

> [!abstract] Why this note exists
> AI has a lot of jargon. If you don't know the vocabulary, you can't follow tutorials, papers, or job descriptions. This is your AI vocabulary reference card.

## Core Concepts Map

```mermaid
mindmap
  root((AI Engineer))
    LLM
      Tokens
      Context Window
      Temperature
    Embeddings
      Vector
      Similarity
      Embedding Model
    RAG
      Retrieval
      Augmented
      Generation
    Agents
      Tools
      Memory
      Planning
    Fine-tuning
      SFT
      RLHF
      LoRA
```

## Concept Glossary

### Prompt
The input text you send to an LLM. Everything the model sees is the prompt.

Types of prompts:
- **System prompt**: Instructions that set the model's behavior/persona
- **User message**: The actual user request
- **Assistant message**: The model's previous replies (in conversation)

### Embeddings
A way to turn text into a list of numbers (a **vector**) that captures *meaning*.

```
"I love AI" → [0.23, -0.87, 0.45, 0.12, ...]  (1536 numbers)
"I enjoy AI" → [0.24, -0.85, 0.44, 0.11, ...]  (very similar!)
"I hate rain" → [-0.56, 0.32, -0.78, ...]        (very different)
```

Similar meanings → vectors are close together in math space.
This is the foundation of **semantic search** and **RAG**.

> [!info] Analogy
> If words were cities on a map, embeddings are the GPS coordinates. "Paris" and "London" are closer to each other than to "Tokyo". Semantically similar words are "close" in vector space.

### RAG (Retrieval-Augmented Generation)
A technique to give an LLM access to your specific documents/data.

```
User: "What is our refund policy?"
    ↓
1. RETRIEVE: Search your docs → find the refund policy paragraph
2. AUGMENT: Add it to the prompt: "Using this context: [refund policy text]..."
3. GENERATE: LLM answers using real data, not hallucination
```

**Why RAG instead of fine-tuning?**
- Fine-tuning bakes knowledge into the model weights (expensive, slow to update)
- RAG retrieves fresh knowledge at runtime (cheap, always up-to-date)

### Agent
An LLM that can take **actions** — it doesn't just respond, it *does things*.

```
User: "Book me a flight to KL next Friday"
    ↓
Agent thinks: "I need to search flights, check calendar, book ticket"
    ↓
Agent calls: search_flights(destination="KL", date="Friday")
Agent calls: check_calendar(date="Friday")
Agent calls: book_flight(flight_id="MH123", ...)
    ↓
Agent responds: "Done! Booked MH123, departs 9am Friday."
```

### Tools / Function Calling
Giving an LLM the ability to call functions/APIs.

```python
# You define a tool:
def get_weather(city: str) -> str:
    return f"28°C, sunny in {city}"

# LLM decides when to call it based on user message
# User: "What's the weather in KL?"
# LLM → calls get_weather("Kuala Lumpur")
# LLM → uses result to answer
```

### Fine-tuning
Taking a pre-trained model and training it further on your specific data.

| Type | What it does |
|------|-------------|
| **SFT** (Supervised Fine-Tuning) | Train on example input-output pairs |
| **RLHF** | Train using human feedback (how GPT-4 was made helpful) |
| **LoRA** | Efficient fine-tuning — only trains small adapters, not full model |

> [!warning] You probably don't need fine-tuning
> 90% of AI engineering tasks are solved with prompt engineering + RAG. Only fine-tune when you have 100s of task-specific examples and prompt engineering fails.

### Vector Database
A database designed to store and search embeddings efficiently.

Normal DB: `WHERE name = "Alice"` (exact match)
Vector DB: `find documents most similar to this query embedding` (semantic match)

Examples: Chroma, Pinecone, Qdrant, FAISS, Weaviate

### MCP (Model Context Protocol)
A protocol that lets AI agents connect to external tools, data sources, and services in a standardized way. Think of it as USB-C for AI tools.

```
Agent ←→ MCP Protocol ←→ Tool (file system, browser, database, API)
```

### Hallucination
When an LLM confidently states something that is false.

> [!danger] The #1 AI engineering problem
> LLMs hallucinate. They don't know what they don't know. Always:
> - Use RAG to ground answers in real data
> - Add verification steps in your agent pipelines
> - Never use LLM output for critical decisions without human review

### Inference vs Training
- **Training**: Teaching the model (costs millions of dollars, weeks of compute)
- **Inference**: Using the trained model to generate responses (costs fractions of a cent per call)

As an AI Engineer, you do **inference** — you call models via API, you don't train them.

### Context Engineering
The art of crafting what goes into the LLM's context window to get the best results.

```
= System prompt + Conversation history + Retrieved documents + User message
```

More important than prompt engineering alone — it's about the *entire context*.

## Checklist

- [ ] Explain embeddings to someone using an analogy
- [ ] Describe RAG in 3 steps (Retrieve, Augment, Generate)
- [ ] Explain what makes an AI agent different from a chatbot
- [ ] Know what tools/function calling is
- [ ] Understand fine-tuning at a high level — and when NOT to use it
- [ ] Know what a vector database is for
- [ ] Understand what hallucination is and why it's dangerous
- [ ] Know the difference: inference vs training
- [ ] Understand MCP at a high level

## Next Steps

You now have the vocabulary. Time to use it.

[[../02-AI-APIs/00-Overview|Stage 2: AI APIs →]]
