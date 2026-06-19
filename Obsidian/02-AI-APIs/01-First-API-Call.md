---
title: First API Call
tags:
  - openai
  - anthropic
  - api
stage: "2"
status: not-started
---

# First API Call

[[00-Overview|← Back to Stage Overview]]

> [!tip] Flutter developer advantage
> You already know how to call REST APIs. An LLM API is just a POST request with a JSON body. The SDKs just wrap that for you.

## The Message Format

Every LLM API uses a similar message format. Understand this once, apply everywhere.

```python
messages = [
    {"role": "system", "content": "You are a helpful AI engineer tutor."},
    {"role": "user", "content": "What is a token?"},
    # After the model responds, you add:
    {"role": "assistant", "content": "A token is a chunk of text..."},
    # Then next user message:
    {"role": "user", "content": "How many tokens is a typical word?"},
]
```

```mermaid
sequenceDiagram
    participant App
    participant API
    App->>API: POST /chat/completions<br/>{system, user messages}
    API->>App: {assistant message, usage}
    App->>API: POST /chat/completions<br/>{system, user, assistant, new user}
    API->>App: {assistant message, usage}
```

## OpenAI SDK

```bash
pip install openai python-dotenv
```

```python
# basic_chat.py
import os
from openai import OpenAI
from dotenv import load_dotenv

load_dotenv()

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

response = client.chat.completions.create(
    model="gpt-4o",
    messages=[
        {"role": "system", "content": "You are a helpful assistant."},
        {"role": "user", "content": "Explain what RAG is in 2 sentences."}
    ],
    temperature=0.7,
    max_tokens=200,
)

# Get the text
print(response.choices[0].message.content)

# Check token usage
print(f"Tokens used: {response.usage.total_tokens}")
print(f"  Input: {response.usage.prompt_tokens}")
print(f"  Output: {response.usage.completion_tokens}")
```

### Streaming (show tokens as they arrive)
```python
# streaming_chat.py
stream = client.chat.completions.create(
    model="gpt-4o",
    messages=[{"role": "user", "content": "Tell me about AI agents"}],
    stream=True,
)

for chunk in stream:
    if chunk.choices[0].delta.content is not None:
        print(chunk.choices[0].delta.content, end="", flush=True)
print()  # newline at end
```

### Conversation Loop
```python
# chatbot.py — keeps conversation history
def chat():
    client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))
    messages = [
        {"role": "system", "content": "You are a helpful AI tutor for a Flutter developer learning AI."}
    ]

    print("Chat started. Type 'quit' to exit.")
    while True:
        user_input = input("You: ").strip()
        if user_input.lower() == "quit":
            break

        messages.append({"role": "user", "content": user_input})

        response = client.chat.completions.create(
            model="gpt-4o",
            messages=messages,
            temperature=0.7,
        )

        assistant_message = response.choices[0].message.content
        messages.append({"role": "assistant", "content": assistant_message})

        print(f"AI: {assistant_message}")

chat()
```

## Anthropic Claude SDK

```bash
pip install anthropic python-dotenv
```

```python
# claude_chat.py
import os
import anthropic
from dotenv import load_dotenv

load_dotenv()

client = anthropic.Anthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))

message = client.messages.create(
    model="claude-sonnet-4-6",
    max_tokens=1024,
    system="You are a helpful AI tutor.",
    messages=[
        {"role": "user", "content": "What is the difference between RAG and fine-tuning?"}
    ]
)

print(message.content[0].text)
print(f"Input tokens: {message.usage.input_tokens}")
print(f"Output tokens: {message.usage.output_tokens}")
```

### Claude Streaming
```python
with client.messages.stream(
    model="claude-sonnet-4-6",
    max_tokens=1024,
    messages=[{"role": "user", "content": "Explain AI agents"}],
) as stream:
    for text in stream.text_stream:
        print(text, end="", flush=True)
```

## Google Gemini SDK

```bash
pip install google-generativeai python-dotenv
```

```python
import google.generativeai as genai
import os

genai.configure(api_key=os.getenv("GOOGLE_API_KEY"))

model = genai.GenerativeModel("gemini-2.0-flash")
response = model.generate_content("What is RAG?")
print(response.text)
```

## Error Handling

```python
from openai import OpenAI, RateLimitError, APIConnectionError, AuthenticationError

try:
    response = client.chat.completions.create(...)
except AuthenticationError:
    print("Invalid API key — check your .env file")
except RateLimitError:
    print("Rate limited — slow down or upgrade plan")
except APIConnectionError:
    print("Network error — check internet connection")
except Exception as e:
    print(f"Unexpected error: {e}")
```

## Checklist

- [ ] Get an API key (OpenAI or Anthropic or Gemini)
- [ ] Set up `.env` file with API key
- [ ] Send first message and print response
- [ ] Read token usage from response
- [ ] Implement streaming
- [ ] Build a conversation loop that keeps history
- [ ] Handle at least 3 types of API errors

## Next

[[02-Prompt-Engineering|Prompt Engineering →]]
