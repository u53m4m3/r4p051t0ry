---
title: Memory & Context Engineering
tags:
  - memory
  - context-engineering
  - agents
stage: "4"
status: not-started
source: "hello-agents Ch8-9"
---

# Memory & Context Engineering

[[00-Overview|← Back to Stage Overview]] | [[03-Frameworks|← Frameworks]]

> [!abstract] From Hello-Agents Chapters 8-9
> Memory is how agents remember things. Context engineering is how you craft what goes into the LLM's window. Together, they determine if your agent "feels" smart or forgetful.

## Types of Memory

```mermaid
graph TD
    A[Agent Memory] --> B[Short-term\nIn-context]
    A --> C[Long-term\nExternal storage]
    A --> D[Episodic\nPast experiences]

    B --> B1[Conversation history\nLast N messages]
    B --> B2[Scratchpad\nCurrent reasoning]
    C --> C1[Vector DB\nSemantic search]
    C --> C2[Key-Value store\nFast lookup]
    C --> C3[SQL database\nStructured data]
    D --> D1[Summaries of\npast conversations]
```

## Short-Term Memory (Conversation History)

The simplest form — just keep the message list.

```python
class ConversationMemory:
    def __init__(self, max_messages: int = 20):
        self.messages = []
        self.max_messages = max_messages

    def add(self, role: str, content: str):
        self.messages.append({"role": role, "content": content})
        # Keep only last N messages (sliding window)
        if len(self.messages) > self.max_messages:
            # Always keep system message if present
            system = [m for m in self.messages if m["role"] == "system"]
            non_system = [m for m in self.messages if m["role"] != "system"]
            self.messages = system + non_system[-self.max_messages:]

    def get(self) -> list[dict]:
        return self.messages
```

### Problem: Long Conversations

After many turns, even 20 messages might be too expensive or lose early context.

**Solution: Summarization**
```python
def summarize_conversation(messages: list[dict]) -> str:
    old_messages = messages[:-6]  # Summarize all but last 6
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{
            "role": "user",
            "content": f"Summarize this conversation in 3-5 bullet points:\n{json.dumps(old_messages)}"
        }],
    )
    return response.choices[0].message.content

# Compress old messages into a summary
summary = summarize_conversation(memory.messages)
memory.messages = [
    {"role": "system", "content": f"Previous conversation summary:\n{summary}"},
    *memory.messages[-6:]  # Keep last 6
]
```

## Long-Term Memory (Vector DB)

For information that persists across conversations.

```python
import chromadb
from openai import OpenAI

client = OpenAI()
chroma = chromadb.PersistentClient(path="./agent_memory")
memory_collection = chroma.get_or_create_collection("long_term_memory")

def remember(content: str, metadata: dict = {}):
    """Store something in long-term memory"""
    embedding = client.embeddings.create(
        input=[content], model="text-embedding-3-small"
    ).data[0].embedding

    memory_collection.add(
        documents=[content],
        embeddings=[embedding],
        metadatas=[metadata],
        ids=[str(hash(content))]
    )

def recall(query: str, k: int = 3) -> list[str]:
    """Retrieve relevant memories"""
    embedding = client.embeddings.create(
        input=[query], model="text-embedding-3-small"
    ).data[0].embedding

    results = memory_collection.query(
        query_embeddings=[embedding],
        n_results=k,
    )
    return results["documents"][0]

# Usage in agent
remember("User prefers Python over JavaScript", {"category": "preference"})
remember("User is building a RAG system for medical documents", {"category": "project"})

# When user asks a question, inject relevant memories
memories = recall("What language should I use?")
# → ["User prefers Python over JavaScript"]
```

## Context Engineering

> [!important] Context Engineering vs Prompt Engineering
> - **Prompt engineering**: crafting individual prompts
> - **Context engineering**: managing the *entire* context window — what goes in, in what order, at what compression level

### The Context Window Budget

```
[System Prompt]        ~500 tokens   (instructions, persona)
[Long-term Memories]   ~500 tokens   (retrieved relevant memories)
[RAG Context]         ~2000 tokens   (retrieved document chunks)
[Conversation History] ~1000 tokens  (last 10 messages)
[Current Message]      ~200 tokens   (user's question)
[Reserved for Output]  ~1000 tokens  (model's response)
────────────────────────────────────
Total                 ~5200 tokens
```

### Context Isolation

Different parts of context should be clearly separated:

```python
system_prompt = """You are a helpful AI assistant.

## Your memories about this user:
{memories}

## Relevant documents:
{rag_context}

## Instructions:
- Answer based on the provided documents and memories
- If you don't know, say "I don't know"
- Be concise"""

def build_context(user_query: str) -> str:
    memories = "\n".join(recall(user_query))
    docs = "\n".join(retrieve_docs(user_query))  # RAG

    return system_prompt.format(
        memories=memories if memories else "No memories yet.",
        rag_context=docs if docs else "No relevant documents.",
    )
```

### Context Compaction

When context gets too long, compress it intelligently.

```python
def compact_context(messages: list[dict], target_tokens: int = 4000) -> list[dict]:
    """Keep most important messages within token budget"""
    # Estimate token count (rough: 1 token ≈ 4 chars)
    def count_tokens(msgs):
        return sum(len(m["content"]) // 4 for m in msgs)

    while count_tokens(messages) > target_tokens and len(messages) > 4:
        # Remove oldest non-system message
        for i, m in enumerate(messages):
            if m["role"] != "system":
                messages.pop(i)
                break

    return messages
```

## Agent with Full Memory System

```python
class MemoryAgent:
    def __init__(self):
        self.client = OpenAI()
        self.short_term = []
        self.long_term_collection = setup_chroma()

    def chat(self, user_message: str) -> str:
        # 1. Retrieve relevant long-term memories
        memories = self.recall(user_message)

        # 2. Retrieve relevant documents (RAG)
        docs = self.retrieve_docs(user_message)

        # 3. Build system context
        system = self._build_system(memories, docs)

        # 4. Prepare messages
        messages = [{"role": "system", "content": system}] + self.short_term + [
            {"role": "user", "content": user_message}
        ]

        # 5. Generate response
        response = self.client.chat.completions.create(
            model="gpt-4o",
            messages=messages,
        )
        answer = response.choices[0].message.content

        # 6. Update memories
        self.short_term.append({"role": "user", "content": user_message})
        self.short_term.append({"role": "assistant", "content": answer})

        # 7. Extract and store important info to long-term memory
        self.maybe_remember(user_message, answer)

        return answer
```

## Checklist

- [ ] Implement a sliding window conversation memory
- [ ] Add summarization when conversation gets too long
- [ ] Store and retrieve memories from a vector DB
- [ ] Build a context template that combines memories + RAG + history
- [ ] Understand the token budget and optimize it
- [ ] Implement context compaction

## Next

[[05-MCP-Protocol|MCP Protocol →]]
