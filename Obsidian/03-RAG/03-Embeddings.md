---
title: Embeddings & Vector Databases
tags:
  - embeddings
  - vector-database
  - chroma
  - qdrant
stage: "3"
status: not-started
source: "all-in-rag Ch3"
---

# Embeddings & Vector Databases

[[00-Overview|← Back to Stage Overview]] | [[02-Data-Preparation|← Data Preparation]]

> [!abstract] From All-in-RAG Chapter 3
> Embeddings convert text into numbers that capture meaning. Vector databases store and search these numbers at scale. Together, they power the "Retrieve" step of RAG.

## What Are Embeddings?

```mermaid
graph LR
    A["'The cat sat'"] --> B[Embedding Model]
    C["'A feline rested'"] --> B
    D["'Stock prices rose'"] --> B
    B --> E["[0.23, -0.87, 0.45, ...]"]
    B --> F["[0.22, -0.86, 0.44, ...]"]
    B --> G["[-0.56, 0.32, -0.78, ...]"]
    E -.similar.- F
    E -.-|different| G
```

Semantically similar text → vectors that are mathematically close.

### Cosine Similarity

The standard way to measure how "close" two vectors are:
- `1.0` = identical meaning
- `0.0` = unrelated
- `-1.0` = opposite meaning

```python
import numpy as np

def cosine_similarity(a, b):
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b))

# Example
emb1 = [0.23, -0.87, 0.45]
emb2 = [0.22, -0.85, 0.44]   # similar
emb3 = [-0.56, 0.32, -0.78]  # different

print(cosine_similarity(emb1, emb2))  # ~0.999
print(cosine_similarity(emb1, emb3))  # ~-0.95
```

## Embedding Models

| Model | Provider | Dimensions | Best For |
|-------|----------|------------|---------|
| `text-embedding-3-small` | OpenAI | 1536 | Good default, cheap |
| `text-embedding-3-large` | OpenAI | 3072 | Higher accuracy |
| `embed-english-v3.0` | Cohere | 1024 | Strong retrieval |
| `gemini-embedding` | Google | 768 | Multimodal |
| `nomic-embed-text` | Nomic | 768 | Open source, local |
| `all-MiniLM-L6-v2` | HuggingFace | 384 | Tiny, fast, free |
| `BAAI/bge-m3` | BAAI | 1024 | Multilingual |

### Generating Embeddings

```python
# OpenAI
from openai import OpenAI
client = OpenAI()

response = client.embeddings.create(
    input=["Hello world", "Goodbye world"],
    model="text-embedding-3-small"
)
embeddings = [item.embedding for item in response.data]
print(f"Dimensions: {len(embeddings[0])}")  # 1536

# Batch multiple texts (more efficient)
texts = ["chunk 1", "chunk 2", "chunk 3", ...]
response = client.embeddings.create(input=texts, model="text-embedding-3-small")

# Free local embeddings with sentence-transformers
from sentence_transformers import SentenceTransformer
model = SentenceTransformer("all-MiniLM-L6-v2")
embeddings = model.encode(["Hello", "World"])
```

## Vector Databases

### Comparison

| Database | Type | Best For | Setup |
|----------|------|---------|-------|
| **Chroma** | Local/cloud | Development, learning | `pip install chromadb` |
| **FAISS** | Local | Fast search, no server needed | `pip install faiss-cpu` |
| **Qdrant** | Self-hosted/cloud | Production, filtering | Docker or cloud |
| **Pinecone** | Managed cloud | Production, serverless | Sign up |
| **Weaviate** | Self-hosted/cloud | Hybrid search | Docker or cloud |
| **LanceDB** | Local/cloud | Local + embedded | `pip install lancedb` |

> [!tip] Learning path
> Start with **Chroma** (zero setup, works great locally). Graduate to **Qdrant** for production.

### Chroma (Start Here)

```python
import chromadb
from chromadb.utils import embedding_functions

# Create client (persistent — saves to disk)
client = chromadb.PersistentClient(path="./chroma_db")

# Use OpenAI embeddings
openai_ef = embedding_functions.OpenAIEmbeddingFunction(
    api_key=os.getenv("OPENAI_API_KEY"),
    model_name="text-embedding-3-small"
)

# Create or get a collection
collection = client.get_or_create_collection(
    name="my_documents",
    embedding_function=openai_ef,
)

# Add documents (Chroma auto-generates embeddings)
collection.add(
    documents=[
        "RAG retrieves relevant chunks before generating",
        "LLMs predict the next token",
        "Agents can call external tools",
    ],
    metadatas=[
        {"source": "guide.pdf", "chapter": 1},
        {"source": "guide.pdf", "chapter": 1},
        {"source": "guide.pdf", "chapter": 2},
    ],
    ids=["doc1", "doc2", "doc3"]
)

# Query
results = collection.query(
    query_texts=["how does retrieval work?"],
    n_results=2,
    where={"chapter": 1}  # metadata filter
)

for doc, dist in zip(results["documents"][0], results["distances"][0]):
    print(f"Distance: {dist:.3f} | {doc[:80]}")
```

### FAISS (Fast, Local, No Server)

```python
import faiss
import numpy as np

# Create index
dimension = 1536  # OpenAI embedding size
index = faiss.IndexFlatL2(dimension)  # L2 distance

# Add embeddings
embeddings_array = np.array(embeddings).astype("float32")
index.add(embeddings_array)

# Search
query_embedding = np.array([query_emb]).astype("float32")
distances, indices = index.search(query_embedding, k=3)

# Retrieve original documents by index
for i, idx in enumerate(indices[0]):
    print(f"Result {i+1}: {documents[idx]} (distance: {distances[0][i]:.3f})")

# Save/load
faiss.write_index(index, "my_index.faiss")
index = faiss.read_index("my_index.faiss")
```

### LangChain Integration

```python
from langchain_openai import OpenAIEmbeddings
from langchain_community.vectorstores import Chroma

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

# Index documents
vectorstore = Chroma.from_documents(
    documents=chunks,
    embedding=embeddings,
    persist_directory="./chroma_db",
    collection_name="my_docs"
)

# Load existing
vectorstore = Chroma(
    persist_directory="./chroma_db",
    embedding_function=embeddings,
    collection_name="my_docs"
)

# Retrieve
retriever = vectorstore.as_retriever(
    search_type="similarity",
    search_kwargs={"k": 5}
)
results = retriever.invoke("What is RAG?")
```

## Index Optimization

- **HNSW** (Hierarchical Navigable Small World): Fast approximate search — used by Qdrant, Weaviate
- **IVF** (Inverted File Index): Groups vectors into clusters for faster search
- **Flat**: Exact search — use for small datasets (<10k docs)

> [!info] For most projects
> Start with flat/exact search. Only optimize when you have 100k+ documents and query speed becomes an issue.

## Checklist

- [ ] Generate embeddings for 5 sentences and compare similarity scores
- [ ] Understand cosine similarity (run the code example)
- [ ] Set up Chroma locally and add documents
- [ ] Query Chroma with a question and inspect returned chunks
- [ ] Try metadata filtering (e.g., only search in one chapter)
- [ ] Try FAISS for purely local embedding search
- [ ] Know when to use Chroma vs FAISS vs Qdrant

## Next

[[04-Retrieval-Optimization|Retrieval Optimization →]]
