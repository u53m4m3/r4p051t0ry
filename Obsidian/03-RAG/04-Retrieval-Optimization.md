---
title: Retrieval Optimization
tags:
  - rag
  - hybrid-search
  - query-rewriting
  - advanced-retrieval
stage: "3"
status: not-started
source: "all-in-rag Ch4"
---

# Retrieval Optimization

[[00-Overview|← Back to Stage Overview]] | [[03-Embeddings|← Embeddings]]

> [!abstract] From All-in-RAG Chapter 4
> Basic semantic search is a good start, but production RAG needs better retrieval. This note covers hybrid search, query optimization, and advanced techniques to dramatically improve retrieval quality.

## The Problem with Basic Retrieval

Basic vector search has weaknesses:
- Misses **exact keyword matches** (e.g., product codes, names)
- Struggles with **short queries**
- Poor on **technical/domain-specific** terms

The fix: **Hybrid search** + **Query optimization**.

## Hybrid Search (Dense + Sparse)

```mermaid
graph TD
    Q[User Query] --> D[Dense Retrieval\nEmbedding similarity]
    Q --> S[Sparse Retrieval\nBM25 keyword match]
    D --> R[Rank Fusion\nRRF Algorithm]
    S --> R
    R --> T[Top-K Results]
```

### Dense Retrieval
Uses embedding similarity (what we've been doing). Great for semantic understanding.

### Sparse Retrieval (BM25)
Classic keyword-based search. Great for exact terms, names, codes.

```python
from rank_bm25 import BM25Okapi

# Tokenize documents
corpus = [doc.page_content.split() for doc in chunks]
bm25 = BM25Okapi(corpus)

# Search
query = "RAG retrieval technique"
scores = bm25.get_scores(query.split())
top_indices = sorted(range(len(scores)), key=lambda i: scores[i], reverse=True)[:5]
```

### Reciprocal Rank Fusion (RRF)
Combines rankings from dense and sparse search.

```python
def reciprocal_rank_fusion(rankings: list[list[int]], k: int = 60) -> list[int]:
    """Merge multiple ranked lists using RRF"""
    scores = {}
    for ranked_list in rankings:
        for rank, doc_id in enumerate(ranked_list):
            if doc_id not in scores:
                scores[doc_id] = 0
            scores[doc_id] += 1 / (k + rank + 1)

    return sorted(scores.keys(), key=lambda x: scores[x], reverse=True)

# Merge dense and sparse results
dense_ids = [0, 2, 5, 1, 3]    # doc indices by dense rank
sparse_ids = [2, 0, 4, 1, 5]   # doc indices by sparse rank
fused = reciprocal_rank_fusion([dense_ids, sparse_ids])
```

## Query Optimization

### Query Rewriting
The user's raw query is often poorly phrased. Rewrite it first.

```python
def rewrite_query(original_query: str) -> str:
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[
            {"role": "system", "content": "Rewrite the user's query to be clearer and more specific for document retrieval. Return only the rewritten query."},
            {"role": "user", "content": original_query}
        ],
        temperature=0,
    )
    return response.choices[0].message.content

# Example
original = "how do i make it faster"
rewritten = rewrite_query(original)
# → "How can I optimize the performance and speed of my RAG retrieval system?"
```

### Multi-Query Retrieval
Generate multiple variations of the query and retrieve for each.

```python
def generate_queries(question: str, n: int = 3) -> list[str]:
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{
            "role": "user",
            "content": f"Generate {n} different ways to ask this question for document retrieval. Return as a JSON list.\nQuestion: {question}"
        }],
        response_format={"type": "json_object"},
    )
    import json
    data = json.loads(response.choices[0].message.content)
    return data.get("queries", [question])

def multi_query_retrieve(question: str, vectorstore, k: int = 3) -> list:
    queries = generate_queries(question)
    all_docs = []
    seen_ids = set()

    for q in queries:
        docs = vectorstore.similarity_search(q, k=k)
        for doc in docs:
            doc_id = hash(doc.page_content)
            if doc_id not in seen_ids:
                all_docs.append(doc)
                seen_ids.add(doc_id)

    return all_docs
```

### Query Decomposition
Break complex questions into sub-questions.

```python
def decompose_query(question: str) -> list[str]:
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{
            "role": "user",
            "content": f"""Break this question into 2-3 simpler sub-questions.
Return as JSON list.
Question: {question}"""
        }],
        response_format={"type": "json_object"},
    )
    data = json.loads(response.choices[0].message.content)
    return data.get("sub_questions", [question])

# "What are the pros and cons of RAG vs fine-tuning?"
# → ["What are the advantages of RAG?",
#    "What are the limitations of RAG?",
#    "When is fine-tuning better than RAG?"]
```

## Re-Ranking

After initial retrieval, re-rank results using a more powerful cross-encoder model.

```python
from sentence_transformers import CrossEncoder

reranker = CrossEncoder("cross-encoder/ms-marco-MiniLM-L-6-v2")

def rerank(query: str, docs: list, top_k: int = 3) -> list:
    """Re-rank documents using a cross-encoder"""
    pairs = [(query, doc.page_content) for doc in docs]
    scores = reranker.predict(pairs)

    # Sort by score descending
    ranked = sorted(zip(scores, docs), key=lambda x: x[0], reverse=True)
    return [doc for _, doc in ranked[:top_k]]

# Usage: retrieve more, then rerank to top K
initial_docs = vectorstore.similarity_search(query, k=20)  # Over-retrieve
final_docs = rerank(query, initial_docs, top_k=3)           # Rerank to top 3
```

## Text2SQL (Query Structured Data with Natural Language)

```python
from langchain_community.utilities import SQLDatabase
from langchain.chains import create_sql_query_chain

# Connect to database
db = SQLDatabase.from_uri("sqlite:///my_database.db")

# Create SQL chain
chain = create_sql_query_chain(ChatOpenAI(model="gpt-4o"), db)

# Ask in natural language
result = chain.invoke({"question": "How many users signed up in January 2024?"})
print(result)  # → SELECT COUNT(*) FROM users WHERE signup_date LIKE '2024-01%'
```

## Advanced: Contextual Compression

Only return the relevant *part* of a chunk, not the whole chunk.

```python
from langchain.retrievers import ContextualCompressionRetriever
from langchain.retrievers.document_compressors import LLMChainExtractor

compressor = LLMChainExtractor.from_llm(ChatOpenAI(model="gpt-4o"))
compression_retriever = ContextualCompressionRetriever(
    base_compressor=compressor,
    base_retriever=vectorstore.as_retriever(search_kwargs={"k": 5})
)

compressed_docs = compression_retriever.invoke("What is hybrid search?")
# Returns only the relevant sentence from each chunk
```

## Checklist

- [ ] Implement BM25 sparse retrieval
- [ ] Implement hybrid search with RRF fusion
- [ ] Try query rewriting and compare results
- [ ] Implement multi-query retrieval
- [ ] Try query decomposition for a complex question
- [ ] Set up a cross-encoder re-ranker
- [ ] Compare: basic retrieval vs hybrid + rerank quality

## Next

[[05-RAG-Evaluation|RAG Evaluation →]]
