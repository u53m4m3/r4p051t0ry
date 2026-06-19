---
title: Stage 5 — Advanced
tags:
  - advanced
  - fine-tuning
  - edge-ai
  - slm
  - local-models
stage: "5"
status: not-started
---

# Stage 5: Advanced

[[../00-Home|← Home]] | [[../04-Agents/00-Overview|← Agents]]

> [!abstract] What this stage covers
> Fine-tuning models, running LLMs locally (Ollama), deploying to edge devices, and training small models (SLM). This is the bridge between AI Engineer and ML Engineer.

## Topics

### Fine-Tuning
Adapting a pre-trained model to your specific domain/task.

**When to fine-tune:**
- Prompt engineering + RAG has failed
- You need a very specific style/format
- You have 500+ high-quality examples
- You need to reduce prompt length (bake instructions into weights)

**Methods:**
| Method | Description | Compute |
|--------|-------------|---------|
| Full fine-tuning | Update all weights | Very high |
| **LoRA** | Train small adapters only | Medium |
| **QLoRA** | LoRA + quantization | Low (runs on laptop!) |
| RLHF | Train with human feedback | Very high |

```bash
# Fine-tuning with HuggingFace + LoRA
pip install transformers peft datasets accelerate bitsandbytes
```

### Local Models with Ollama

Run open-source models on your own machine — no API costs, no data privacy concerns.

```bash
# Install Ollama
brew install ollama

# Pull and run a model
ollama pull llama3
ollama run llama3

# List available models
ollama list
```

```python
# Use Ollama via API (compatible with OpenAI format)
from openai import OpenAI

client = OpenAI(
    base_url="http://localhost:11434/v1",
    api_key="ollama",  # required but ignored
)

response = client.chat.completions.create(
    model="llama3",
    messages=[{"role": "user", "content": "Explain RAG"}],
)
print(response.choices[0].message.content)
```

**Models to know:**
| Model | Size | Best For |
|-------|------|---------|
| llama3 8B | ~5GB | General use, fast |
| mistral 7B | ~4GB | Good reasoning |
| qwen2 7B | ~5GB | Multilingual |
| phi3 mini | ~2GB | Very fast, small |
| codellama 7B | ~4GB | Code generation |
| nomic-embed | ~300MB | Embeddings (free!) |

### Edge AI / SLM (Small Language Models)

Running AI directly on mobile/edge devices — no internet required.

**Frameworks:**
| Framework | Platform | Notes |
|-----------|---------|-------|
| **Transformers.js** | Web/Node.js | Run ONNX models in browser |
| **MediaPipe** | Mobile/Web | Google's edge AI framework |
| **Core ML** | iOS/macOS | Apple's ML runtime |
| **TFLite** | Android | TensorFlow for mobile |
| **llama.cpp** | Any | C++ inference for any platform |

**For Flutter devs — your advantage:**
- You already build mobile apps
- Edge AI = AI that runs inside your Flutter app
- No API calls, no latency, works offline

```dart
// Flutter + TFLite example (conceptual)
import 'package:tflite_flutter/tflite_flutter.dart';

final interpreter = await Interpreter.fromAsset('model.tflite');
final output = await interpreter.run(input);
```

### HuggingFace Ecosystem

The "GitHub for AI models." Learn to navigate it.

- **Model Hub**: Browse/download 500k+ models
- **Datasets**: Download training datasets
- **Spaces**: Deploy AI demos
- **Inference API**: Use models via API without GPU

```python
# Use any HuggingFace model
from transformers import pipeline

# Sentiment analysis
classifier = pipeline("sentiment-analysis")
result = classifier("I love building AI systems!")
# [{'label': 'POSITIVE', 'score': 0.9998}]

# Text generation with a local model
generator = pipeline("text-generation", model="gpt2")
result = generator("Python is great for AI because", max_length=50)

# Embeddings
from sentence_transformers import SentenceTransformer
model = SentenceTransformer("all-MiniLM-L6-v2")
embedding = model.encode("Hello world")
```

## Checklist

### Fine-Tuning
- [ ] Understand when fine-tuning is (and isn't) the right choice
- [ ] Know what LoRA and QLoRA are
- [ ] Fine-tune a small model on a custom dataset (e.g., on Google Colab)
- [ ] Compare fine-tuned model vs base model + few-shot prompt

### Local Models
- [ ] Install Ollama and run llama3 locally
- [ ] Call Ollama via Python using the OpenAI-compatible API
- [ ] Build a local RAG system using Ollama + Chroma + nomic-embed

### HuggingFace
- [ ] Browse HuggingFace Hub and find a model for a task
- [ ] Use `pipeline()` for 3 different tasks
- [ ] Download and run a model locally with transformers

### Edge AI (Flutter Integration)
- [ ] Understand the Flutter + ML integration options
- [ ] Run a TFLite image classification model in a Flutter app
- [ ] Know the difference: on-device model vs API call

## Mini Projects

> [!example] Project Ideas for Stage 5
> 1. **Local RAG**: Full RAG pipeline using only local models (Ollama + Chroma + nomic-embed) — zero API costs
> 2. **Fine-tuned Classifier**: Fine-tune a BERT model to classify your documents
> 3. **Edge Chatbot**: Build a Flutter app with a local LLM via llama.cpp

[[../06-Projects/00-Project-Ideas|Projects →]]
