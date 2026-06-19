---
title: Data Preparation
tags:
  - rag
  - chunking
  - data-loading
stage: "3"
status: not-started
source: "all-in-rag Ch2"
---

# Data Preparation

[[00-Overview|← Back to Stage Overview]] | [[01-RAG-Intro|← RAG Intro]]

> [!abstract] From All-in-RAG Chapter 2
> Garbage in, garbage out. If your documents are poorly loaded or chunked, your RAG will fail no matter how good your retrieval is. Data preparation is 40% of a good RAG system.

## Document Loading

### Supported Document Types

| Format | Loader | Notes |
|--------|--------|-------|
| PDF | `PyPDFLoader` | Most common; can lose formatting |
| Word (.docx) | `Docx2txtLoader` | Good text extraction |
| Webpage | `WebBaseLoader` | Scrapes HTML |
| CSV | `CSVLoader` | Each row = a document |
| Markdown | `UnstructuredMarkdownLoader` | Good for code docs |
| JSON | `JSONLoader` | Specify jq path |
| YouTube | `YoutubeLoader` | Gets transcript |
| Notion | `NotionDBLoader` | Via API |

```python
from langchain_community.document_loaders import (
    PyPDFLoader,
    WebBaseLoader,
    CSVLoader,
    DirectoryLoader,
)

# Load PDF
pdf = PyPDFLoader("report.pdf").load()

# Load webpage
web = WebBaseLoader("https://example.com/docs").load()

# Load all PDFs in a folder
all_pdfs = DirectoryLoader("./docs/", glob="**/*.pdf", loader_cls=PyPDFLoader).load()

print(f"Total documents: {len(all_pdfs)}")
print(f"First doc metadata: {all_pdfs[0].metadata}")
```

### Document Metadata
Every document chunk should carry metadata for source tracking.

```python
from langchain.schema import Document

doc = Document(
    page_content="RAG is a retrieval technique...",
    metadata={
        "source": "ai_guide.pdf",
        "page": 5,
        "chapter": "Chapter 3",
        "date": "2024-01-15",
    }
)
```

## Text Chunking

### Why Chunking?
- LLMs have token limits → can't fit a whole book in context
- Retrieval works best on focused, specific chunks
- Too large = irrelevant content dilutes relevance
- Too small = missing context

```mermaid
graph LR
    A["Full Document\n(100 pages)"] --> B[Chunker]
    B --> C["Chunk 1\n(1000 chars)"]
    B --> D["Chunk 2\n(1000 chars)"]
    B --> E["Chunk 3\n(1000 chars)"]
    C --> F[(Vector DB)]
    D --> F
    E --> F
```

### Chunking Strategies

#### 1. Fixed-Size Chunking (Simple, Fast)
```python
from langchain.text_splitter import CharacterTextSplitter

splitter = CharacterTextSplitter(
    chunk_size=1000,    # characters
    chunk_overlap=100,  # overlap to avoid losing context at boundaries
    separator="\n\n",
)
chunks = splitter.split_documents(documents)
```

**Pros**: Simple, predictable
**Cons**: May break sentences, paragraphs awkwardly

#### 2. Recursive Character Splitter (Recommended Default)
```python
from langchain.text_splitter import RecursiveCharacterTextSplitter

splitter = RecursiveCharacterTextSplitter(
    chunk_size=1000,
    chunk_overlap=200,
    # Tries these separators in order: paragraphs → sentences → words
    separators=["\n\n", "\n", ". ", " ", ""]
)
chunks = splitter.split_documents(documents)
```

**Pros**: Respects natural text boundaries
**Cons**: Chunk sizes vary

#### 3. Markdown-Aware Splitter
```python
from langchain.text_splitter import MarkdownHeaderTextSplitter

splitter = MarkdownHeaderTextSplitter(
    headers_to_split_on=[
        ("#", "h1"),
        ("##", "h2"),
        ("###", "h3"),
    ]
)
chunks = splitter.split_text(markdown_text)
# Each chunk includes header metadata
```

**Best for**: Documentation, README files, Obsidian notes

#### 4. Semantic Chunking (Best Quality, Slower)
```python
from langchain_experimental.text_splitter import SemanticChunker
from langchain_openai import OpenAIEmbeddings

splitter = SemanticChunker(
    embeddings=OpenAIEmbeddings(),
    breakpoint_threshold_type="percentile",
)
chunks = splitter.split_documents(documents)
```

**Pros**: Chunks are semantically coherent (not just size-based)
**Cons**: Slow (needs embeddings per sentence), costs money

### Chunking Strategy Guide

| Content Type | Recommended Strategy | Chunk Size |
|-------------|---------------------|------------|
| Technical docs | Markdown-aware | 500-1000 |
| PDFs | Recursive | 1000-1500 |
| Code | By function/class | Variable |
| Chat history | Fixed-size | 500-800 |
| Legal/long-form | Recursive | 1500-2000 |

> [!tip] Start with Recursive + 1000 chars overlap 200
> This works well for 80% of use cases. Only optimize if retrieval quality is poor.

## Inspecting Your Chunks

```python
def inspect_chunks(chunks, sample_n=5):
    sizes = [len(c.page_content) for c in chunks]
    print(f"Total chunks: {len(chunks)}")
    print(f"Avg size: {sum(sizes)/len(sizes):.0f} chars")
    print(f"Min: {min(sizes)}, Max: {max(sizes)}")
    print()
    for i, chunk in enumerate(chunks[:sample_n]):
        print(f"--- Chunk {i+1} ({len(chunk.page_content)} chars) ---")
        print(chunk.page_content[:200])
        print(f"Metadata: {chunk.metadata}")
        print()

inspect_chunks(chunks)
```

## Checklist

- [ ] Load at least 3 different document types (PDF, webpage, text)
- [ ] Add metadata (source, date) to each document
- [ ] Try fixed-size chunking and inspect the results
- [ ] Try recursive chunking and compare
- [ ] Try markdown-aware chunking on a markdown file
- [ ] Understand the chunk_overlap parameter and why it exists
- [ ] Write an inspection function to visualize your chunks

## Next

[[03-Embeddings|Embeddings & Vector Databases →]]
