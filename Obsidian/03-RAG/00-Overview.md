---
title: Stage 3 — RAG
tags:
  - rag
  - retrieval
  - embeddings
  - vector-database
stage: "3"
status: not-started
source: "https://github.com/datawhalechina/all-in-rag"
---

# Stage 3: RAG (Retrieval-Augmented Generation)

[[../00-Home|← Home]] | [[../02-AI-APIs/00-Overview|← AI APIs]]

> [!abstract] What is RAG?
> RAG lets you give an LLM access to YOUR documents at query time. Instead of relying on what the model was trained on (which may be outdated or wrong), you retrieve relevant chunks from your own knowledge base and inject them into the prompt.

## The RAG Pipeline

```mermaid
graph TD
    subgraph Indexing ["Indexing (one-time setup)"]
        A[Your Documents] --> B[Load & Split into Chunks]
        B --> C[Generate Embeddings]
        C --> D[(Vector Database)]
    end

    subgraph Retrieval ["Runtime (per query)"]
        E[User Question] --> F[Embed the Question]
        F --> G[Similarity Search in Vector DB]
        G --> H[Top-K Relevant Chunks]
    end

    subgraph Generation ["Generation"]
        H --> I[Build Prompt:\nContext + Question]
        I --> J[LLM]
        J --> K[Answer]
    end

    D --> G
```

## Source: All-in-RAG

This stage follows the [All-in-RAG](https://github.com/datawhalechina/all-in-rag) curriculum.

| All-in-RAG Chapter | Our Note | Topic |
|-------------------|----------|-------|
| Ch1: 解锁RAG | [[01-RAG-Intro]] | RAG intro, 4-step quickstart |
| Ch2: 数据准备 | [[02-Data-Preparation]] | Data loading, text chunking |
| Ch3: 索引构建 | [[03-Embeddings]] | Vector embeddings, multimodal, vector DBs |
| Ch4: 检索优化 | [[04-Retrieval-Optimization]] | Hybrid search, query construction, Text2SQL |
| Ch5: 生成集成 | [[03-Embeddings]] | Formatted generation |
| Ch6: RAG评估 | [[05-RAG-Evaluation]] | Evaluation metrics and tools |
| Ch7: 高级RAG | [[04-Retrieval-Optimization]] | Knowledge graph RAG |
| Ch8-9: 项目实战 | [[../06-Projects/00-Project-Ideas]] | Full RAG project |

## Notes in this Stage

- [[01-RAG-Intro|RAG Introduction]] — What, why, and a 4-step quickstart
- [[02-Data-Preparation|Data Preparation]] — Loading documents and chunking strategies
- [[03-Embeddings|Embeddings & Vector DBs]] — How vectors work, which DB to pick
- [[04-Retrieval-Optimization|Retrieval Optimization]] — Hybrid search, query rewriting, advanced techniques
- [[05-RAG-Evaluation|RAG Evaluation]] — How to know if your RAG is working

## Stage Checklist

### Foundations
- [ ] Explain RAG in 3 sentences to a non-technical person
- [ ] Understand why RAG beats fine-tuning for dynamic/private data
- [ ] Know the two phases: Indexing (offline) vs Retrieval (online)

### Data Preparation
- [ ] Load a PDF, Word doc, or webpage into Python
- [ ] Split document into chunks (fixed-size, sentence, recursive)
- [ ] Understand the trade-off: chunk too large vs too small
- [ ] Handle metadata (source, page number, date) per chunk

### Embeddings
- [ ] Generate an embedding for a sentence using an API
- [ ] Understand what cosine similarity means
- [ ] Know 3 embedding models (OpenAI, Cohere, open-source)
- [ ] Understand multimodal embeddings (text + image)

### Vector Database
- [ ] Store embeddings in Chroma (local, easy to start)
- [ ] Query by semantic similarity
- [ ] Understand FAISS vs managed (Pinecone, Qdrant)
- [ ] Add metadata filters to narrow search

### Retrieval Optimization
- [ ] Implement basic dense retrieval
- [ ] Understand sparse retrieval (BM25 keyword search)
- [ ] Implement hybrid search (dense + sparse)
- [ ] Try query rewriting to improve retrieval
- [ ] Implement re-ranking of results

### RAG Evaluation
- [ ] Understand: context precision, context recall, answer faithfulness
- [ ] Run basic evaluation on your RAG system
- [ ] Know at least one evaluation tool (RAGAS, DeepEval)

## Mini Project for this Stage

> [!example] Stage Project: Document Q&A
> Build a RAG app that:
> 1. Takes a folder of PDF/text documents
> 2. Chunks and indexes them into Chroma
> 3. Accepts user questions
> 4. Retrieves top-3 relevant chunks
> 5. Answers with source citations
>
> Use case: "Ask questions about your resume" or "Q&A on a technical book"

## Tech Stack for This Stage

| Component | Recommended | Alternative |
|-----------|-------------|-------------|
| Document Loading | LangChain loaders | LlamaIndex readers |
| Chunking | RecursiveTextSplitter | Semantic chunking |
| Embedding | OpenAI text-embedding-3-small | Sentence-transformers |
| Vector DB | Chroma (local) | Qdrant, Pinecone |
| Retrieval | LangChain Retriever | Manual |
| Framework | LangChain | LlamaIndex |

## Estimated Time

> [!info]
> - RAG Intro & quickstart: ~3 days
> - Data Preparation: ~3 days
> - Embeddings & Vector DB: ~4 days
> - Retrieval Optimization: ~1 week
> - Evaluation: ~2 days
> - Mini Project: ~1 week
> - **Total: ~3-4 weeks**
