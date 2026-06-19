---
title: Python Survival Kit
tags:
  - python
  - foundations
stage: "0"
status: not-started
---

# Python Survival Kit

[[00-Overview|← Back to Stage Overview]]

> [!tip] For Flutter/Dart developers
> You already know programming. Python is just Dart with different syntax. Focus on the *differences*, not relearning from scratch.

## Dart → Python: Syntax Comparison

| Concept | Dart / Flutter | Python |
|---------|---------------|--------|
| Print | `print("hello")` | `print("hello")` |
| Variable | `var x = 5;` | `x = 5` |
| String | `String name = "Ali"` | `name = "Ali"` |
| List | `List<int> nums = [1,2,3]` | `nums = [1, 2, 3]` |
| Map/Dict | `Map<String, int> m = {}` | `m = {}` |
| Function | `int add(int a, int b) { return a+b; }` | `def add(a, b): return a + b` |
| Null check | `name ?? "default"` | `name or "default"` |
| Async | `Future<String> fetch()` | `async def fetch()` |
| Await | `await fetchData()` | `await fetch_data()` |
| For loop | `for (var x in list)` | `for x in list:` |
| If | `if (x > 0) { }` | `if x > 0:` |

> [!warning] Key Differences
> - No semicolons in Python
> - Indentation IS the block structure (no curly braces)
> - No type declarations required (but you can add them with type hints)
> - No `final`/`const` — just assign the variable

## Setup

### Install Python
```bash
# Check if installed
python3 --version

# Install via homebrew (macOS)
brew install python
```

### Virtual Environment (like Flutter's pub packages, but isolated per project)
```bash
# Create a virtual environment
python3 -m venv .venv

# Activate it (macOS/Linux)
source .venv/bin/activate

# Install packages
pip install requests openai anthropic

# Deactivate when done
deactivate
```

> [!info] Why venv?
> Think of it like having separate `pubspec.yaml` per project. Each project has its own packages without conflicts.

## Python Essentials

### Variables and Types
```python
# No type required (but you can add hints)
name = "Flutter Dev"
age = 25
is_learning = True
score = 9.5

# Type hints (optional but good practice)
name: str = "Flutter Dev"
age: int = 25
```

### Lists (like Dart List)
```python
topics = ["python", "llm", "rag", "agents"]

# Access
first = topics[0]         # "python"
last = topics[-1]         # "agents"

# Slice
some = topics[1:3]        # ["llm", "rag"]

# Loop
for topic in topics:
    print(topic)

# List comprehension (powerful Pythonic shortcut)
upper = [t.upper() for t in topics]
```

### Dicts (like Dart Map)
```python
model_info = {
    "name": "claude-sonnet-4-6",
    "provider": "anthropic",
    "context_window": 200000
}

# Access
name = model_info["name"]
name = model_info.get("name", "unknown")  # safe access with default

# Loop
for key, value in model_info.items():
    print(f"{key}: {value}")
```

### Functions
```python
def greet(name: str, greeting: str = "Hello") -> str:
    return f"{greeting}, {name}!"

# Call
print(greet("Flutter Dev"))         # Hello, Flutter Dev!
print(greet("Flutter Dev", "Hi"))   # Hi, Flutter Dev!
```

### Calling HTTP APIs (like Dio in Flutter)
```python
import requests

# GET request
response = requests.get("https://api.example.com/data")
data = response.json()   # parse JSON → dict
print(data)

# POST request (like calling an LLM API)
response = requests.post(
    "https://api.openai.com/v1/chat/completions",
    headers={"Authorization": "Bearer YOUR_API_KEY"},
    json={
        "model": "gpt-4o",
        "messages": [{"role": "user", "content": "Hello!"}]
    }
)
result = response.json()
print(result["choices"][0]["message"]["content"])
```

### Async/Await (same concept as Flutter)
```python
import asyncio
import httpx  # async version of requests

async def fetch_ai_response(prompt: str) -> str:
    async with httpx.AsyncClient() as client:
        response = await client.post(
            "https://api.openai.com/v1/chat/completions",
            json={"model": "gpt-4o", "messages": [{"role": "user", "content": prompt}]}
        )
        return response.json()["choices"][0]["message"]["content"]

# Run async function
result = asyncio.run(fetch_ai_response("What is RAG?"))
print(result)
```

### Reading Files (important for RAG later)
```python
# Read text file
with open("document.txt", "r") as f:
    content = f.read()

# Read all lines
with open("document.txt", "r") as f:
    lines = f.readlines()

# Write to file
with open("output.txt", "w") as f:
    f.write("Hello from Python!")
```

### Environment Variables (for API keys — never hardcode!)
```python
import os
from dotenv import load_dotenv  # pip install python-dotenv

load_dotenv()  # loads .env file

api_key = os.getenv("OPENAI_API_KEY")
```

```bash
# .env file (never commit this to git!)
OPENAI_API_KEY=sk-...
ANTHROPIC_API_KEY=sk-ant-...
```

## Checklist

- [ ] Install Python 3.12+ and verify with `python3 --version`
- [ ] Create and activate a virtual environment
- [ ] Install `requests`, `httpx`, `python-dotenv`
- [ ] Write a script using variables, lists, and dicts
- [ ] Write a function with type hints
- [ ] Call a public API (e.g., `https://httpbin.org/get`) and print the response
- [ ] Set up a `.env` file and read a variable from it
- [ ] Understand the difference between sync and async Python

## Resources

- [Python official tutorial](https://docs.python.org/3/tutorial/) — Start from section 3
- [Real Python](https://realpython.com) — Practical Python articles
- [httpx docs](https://www.python-httpx.org/) — Async HTTP client

## Next

[[02-How-LLMs-Work|How LLMs Work →]]
