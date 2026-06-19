---
title: RAG Introduction
tags:
  - rag
  - intro
stage: "3"
status: not-started
source: "all-in-rag Ch1"
---

# RAG Introduction

[[00-Overview|← Back to Stage Overview]]

> [!quote] From All-in-RAG (Chapter 1)
> RAG = Retrieval + Augmented + Generation. Retrieve relevant knowledge, augment the prompt with it, generate an accurate answer.

## Why RAG?

### The Problem with LLMs Alone

| Problem | Symptom | RAG Fix |
|---------|---------|---------|
| Knowledge cutoff | "I don't know about events after 2024" | Inject current documents |
| No private data | Can't answer about your company docs | Inject your docs at runtime |
| Hallucination | Makes up facts confidently | Ground answers in real retrieved text |
| Context limit | Can't fit 1000 pages in prompt | Only inject relevant chunks |

### RAG vs Fine-tuning

```mermaid
graph LR
    A[New Knowledge Needed] --> B{How often\ndoes it change?}
    B -->|Rarely / Static| C[Fine-tuning]
    B -->|Frequently / Dynamic| D[RAG]
    C --> C1[Train model on data\nExpensive, slow to update]
    D --> D1[Retrieve at runtime\nCheap, always fresh]
```

## The 4-Step RAG Quickstart

### Environment Setup
```bash
pip install langchain langchain-openai chromadb python-dotenv
```

### Step 1: Load your documents
```python
from langchain_community.document_loaders import PyPDFLoader, TextLoader

# Load a PDF
loader = PyPDFLoader("my_document.pdf")
documents = loader.load()

# Load a text file
loader = TextLoader("my_notes.txt")
documents = loader.load()

print(f"Loaded {len(documents)} pages/documents")
print(documents[0].page_content[:200])  # Preview first chunk
```

### Step 2: Split into chunks
```python
from langchain.text_splitter import RecursiveCharacterTextSplitter

splitter = RecursiveCharacterTextSplitter(
    chunk_size=1000,       # ~750 words per chunk
    chunk_overlap=200,     # 200 char overlap between chunks (for context continuity)
    separators=["\n\n", "\n", " ", ""]
)

chunks = splitter.split_documents(documents)
print(f"Split into {len(chunks)} chunks")
```

### Step 3: Embed and store in vector database
```python
from langchain_openai import OpenAIEmbeddings
from langchain_community.vectorstores import Chroma

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

# Create vector store (stores embeddings + documents)
vectorstore = Chroma.from_documents(
    documents=chunks,
    embedding=embeddings,
    persist_directory="./chroma_db"  # Save to disk
)

print("Documents indexed successfully!")
```

### Step 4: Query — Retrieve + Generate
```python
from langchain_openai import ChatOpenAI
from langchain.chains import RetrievalQA

llm = ChatOpenAI(model="gpt-4o", temperature=0)

# Create a retrieval QA chain
qa_chain = RetrievalQA.from_chain_type(
    llm=llm,
    retriever=vectorstore.as_retriever(search_kwargs={"k": 3}),
    return_source_documents=True,
)

# Ask a question
result = qa_chain.invoke({"query": "What is the main topic of this document?"})
print(result["result"])
print("\nSources:")
for doc in result["source_documents"]:
    print(f"  - {doc.metadata.get('source', 'unknown')}")
```

## Manual RAG (No Framework — Good for Learning)

```python
import os
from openai import OpenAI
import chromadb

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))
chroma_client = chromadb.Client()
collection = chroma_client.create_collection("my_docs")

def add_documents(texts: list[str], ids: list[str]):
    """Add documents to vector store"""
    # Generate embeddings
    response = client.embeddings.create(
        input=texts,
        model="text-embedding-3-small"
    )
    embeddings = [e.embedding for e in response.data]

    # Store in Chroma
    collection.add(
        embeddings=embeddings,
        documents=texts,
        ids=ids,
    )

def retrieve(query: str, k: int = 3) -> list[str]:
    """Retrieve most relevant chunks"""
    # Embed the query
    response = client.embeddings.create(
        input=[query],
        model="text-embedding-3-small"
    )
    query_embedding = response.data[0].embedding

    # Search
    results = collection.query(
        query_embeddings=[query_embedding],
        n_results=k,
    )
    return results["documents"][0]

def rag_answer(question: str) -> str:
    """Full RAG pipeline"""
    # 1. Retrieve relevant chunks
    chunks = retrieve(question)
    context = "\n\n".join(chunks)

    # 2. Build augmented prompt
    prompt = f"""Answer the question using ONLY the context below.
If the answer isn't in the context, say "I don't know."

Context:
{context}

Question: {question}
Answer:"""

    # 3. Generate
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{"role": "user", "content": prompt}],
        temperature=0,
    )
    return response.choices[0].message.content

# Test it
add_documents(
    texts=["RAG stands for Retrieval-Augmented Generation. It helps LLMs answer questions about private data."],
    ids=["doc1"]
)
print(rag_answer("What does RAG stand for?"))
```

## Checklist

- [ ] Understand why RAG solves hallucination and knowledge cutoff
- [ ] Know when to use RAG vs fine-tuning
- [ ] Run the 4-step quickstart with a document of your choice
- [ ] Build the manual RAG version (without framework)
- [ ] Inspect the retrieved chunks — are they relevant?
- [ ] Try a question the RAG can't answer and see it say "I don't know"

## Next

[[02-Data-Preparation|Data Preparation →]]
