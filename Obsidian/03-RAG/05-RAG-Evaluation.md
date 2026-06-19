---
title: RAG Evaluation
tags:
  - rag
  - evaluation
  - ragas
stage: "3"
status: not-started
source: "all-in-rag Ch6"
---

# RAG Evaluation

[[00-Overview|← Back to Stage Overview]] | [[04-Retrieval-Optimization|← Retrieval Optimization]]

> [!abstract] From All-in-RAG Chapter 6
> "How do I know my RAG is working?" — This is the question every AI engineer needs to answer. RAG evaluation gives you metrics to measure and improve your system.

## Why Evaluate?

Without evaluation, you're flying blind. You might:
- Think RAG is working when it's hallucinating
- Not know which retrieval strategy is actually better
- Miss that your chunking strategy is causing failures

## Key Metrics

```mermaid
graph TD
    A[RAG Evaluation] --> B[Retrieval Quality]
    A --> C[Generation Quality]
    B --> B1[Context Precision\nAre retrieved chunks relevant?]
    B --> B2[Context Recall\nAre all relevant chunks found?]
    C --> C1[Answer Faithfulness\nDoes answer come from context?]
    C --> C2[Answer Relevance\nDoes answer address the question?]
```

| Metric | Question | Good Score |
|--------|---------|------------|
| **Context Precision** | Of retrieved chunks, what % are relevant? | > 0.8 |
| **Context Recall** | Of all relevant info, what % was retrieved? | > 0.7 |
| **Answer Faithfulness** | Is the answer grounded in the retrieved context? | > 0.9 |
| **Answer Relevance** | Does the answer actually address the question? | > 0.8 |

## RAGAS Framework

```bash
pip install ragas
```

```python
from ragas import evaluate
from ragas.metrics import (
    faithfulness,
    answer_relevancy,
    context_precision,
    context_recall,
)
from datasets import Dataset

# Prepare evaluation dataset
eval_data = {
    "question": [
        "What is RAG?",
        "How does hybrid search work?",
    ],
    "answer": [
        "RAG stands for Retrieval-Augmented Generation...",
        "Hybrid search combines dense and sparse retrieval...",
    ],
    "contexts": [
        ["RAG retrieves relevant docs...", "Augmentation adds them to prompt..."],
        ["Dense retrieval uses embeddings...", "Sparse uses BM25..."],
    ],
    "ground_truth": [
        "RAG stands for Retrieval-Augmented Generation",
        "Hybrid search combines vector similarity and keyword matching",
    ]
}

dataset = Dataset.from_dict(eval_data)

result = evaluate(
    dataset=dataset,
    metrics=[faithfulness, answer_relevancy, context_precision, context_recall],
)

print(result)
# {'faithfulness': 0.92, 'answer_relevancy': 0.88, 'context_precision': 0.85, 'context_recall': 0.79}
```

## Manual Evaluation (Simple)

```python
def evaluate_rag_manually(qa_pairs: list[dict], rag_fn) -> dict:
    """
    qa_pairs: [{"question": "...", "expected_answer": "..."}]
    """
    results = []
    for pair in qa_pairs:
        actual = rag_fn(pair["question"])
        results.append({
            "question": pair["question"],
            "expected": pair["expected_answer"],
            "actual": actual,
        })

    # Use LLM to judge
    judgements = []
    for r in results:
        response = client.chat.completions.create(
            model="gpt-4o",
            messages=[{
                "role": "user",
                "content": f"""Rate this RAG answer on a scale of 1-5.
Question: {r['question']}
Expected: {r['expected']}
Actual: {r['actual']}
Return JSON: {{"score": 1-5, "reason": "..."}}"""
            }],
            response_format={"type": "json_object"},
        )
        judgements.append(json.loads(response.choices[0].message.content))

    avg_score = sum(j["score"] for j in judgements) / len(judgements)
    return {"average_score": avg_score, "judgements": judgements}
```

## Building Your Test Set

> [!tip] Golden dataset
> Create 20-50 question-answer pairs from your documents. This becomes your benchmark — run it every time you change your RAG pipeline.

```python
# Generate test questions from your documents automatically
def generate_test_questions(chunks: list, n: int = 20) -> list[dict]:
    questions = []
    for chunk in random.sample(chunks, min(n, len(chunks))):
        response = client.chat.completions.create(
            model="gpt-4o",
            messages=[{
                "role": "user",
                "content": f"""Generate a question that can be answered from this text.
Return JSON: {{"question": "...", "answer": "..."}}

Text: {chunk.page_content}"""
            }],
            response_format={"type": "json_object"},
        )
        qa = json.loads(response.choices[0].message.content)
        qa["source_chunk"] = chunk.page_content
        questions.append(qa)
    return questions
```

## Checklist

- [ ] Understand the 4 key RAG metrics (precision, recall, faithfulness, relevance)
- [ ] Create a small golden test set (10+ Q&A pairs from your documents)
- [ ] Run RAGAS evaluation on your RAG pipeline
- [ ] Compare metrics before and after retrieval optimization
- [ ] Identify the weakest metric and improve it

## Stage Complete!

> [!success] You've finished Stage 3: RAG
> You can now build end-to-end RAG systems with proper evaluation. Next: AI Agents.

[[../04-Agents/00-Overview|Stage 4: AI Agents →]]
