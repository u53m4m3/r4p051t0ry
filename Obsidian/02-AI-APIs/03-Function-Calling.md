---
title: Function Calling & Tools
tags:
  - function-calling
  - tools
  - agents
stage: "2"
status: not-started
---

# Function Calling & Tools

[[00-Overview|← Back to Stage Overview]] | [[02-Prompt-Engineering|← Prompt Engineering]]

> [!abstract] Why this matters
> Function calling is the bridge between LLMs and real-world actions. It's what turns a chatbot into an agent. This is one of the most important concepts in AI engineering.

## How It Works

```mermaid
sequenceDiagram
    participant User
    participant App
    participant LLM
    participant Tool

    User->>App: "What's the weather in KL?"
    App->>LLM: message + tool definitions
    LLM->>App: tool_call: get_weather("Kuala Lumpur")
    App->>Tool: execute get_weather("Kuala Lumpur")
    Tool->>App: "28°C, Sunny"
    App->>LLM: tool result: "28°C, Sunny"
    LLM->>App: "The weather in KL is 28°C and sunny!"
    App->>User: "The weather in KL is 28°C and sunny!"
```

> [!important] Key insight
> The LLM never *executes* the function. It only decides *which* function to call and with *what* arguments. **Your code** executes the function and returns the result.

## OpenAI Function Calling

### Step 1: Define your tools
```python
tools = [
    {
        "type": "function",
        "function": {
            "name": "get_weather",
            "description": "Get current weather for a city",
            "parameters": {
                "type": "object",
                "properties": {
                    "city": {
                        "type": "string",
                        "description": "The city name, e.g. 'Kuala Lumpur'"
                    },
                    "unit": {
                        "type": "string",
                        "enum": ["celsius", "fahrenheit"],
                        "description": "Temperature unit"
                    }
                },
                "required": ["city"]
            }
        }
    }
]
```

### Step 2: Send to API with tools
```python
response = client.chat.completions.create(
    model="gpt-4o",
    messages=[{"role": "user", "content": "What's the weather in Kuala Lumpur?"}],
    tools=tools,
    tool_choice="auto",  # Let the model decide when to use tools
)

message = response.choices[0].message
```

### Step 3: Check if model wants to call a tool
```python
if message.tool_calls:
    tool_call = message.tool_calls[0]
    function_name = tool_call.function.name
    arguments = json.loads(tool_call.function.arguments)
    print(f"Model wants to call: {function_name}({arguments})")
    # → Model wants to call: get_weather({'city': 'Kuala Lumpur'})
```

### Step 4: Execute the function
```python
def get_weather(city: str, unit: str = "celsius") -> str:
    # In reality: call a weather API
    return f"28°C, Sunny in {city}"

result = get_weather(**arguments)
```

### Step 5: Send result back to model
```python
# Add the assistant message (with tool_calls) to history
messages = [
    {"role": "user", "content": "What's the weather in Kuala Lumpur?"},
    message,  # assistant message with tool_call
    {
        "role": "tool",
        "tool_call_id": tool_call.id,
        "content": result,
    }
]

# Get final response
final_response = client.chat.completions.create(
    model="gpt-4o",
    messages=messages,
    tools=tools,
)
print(final_response.choices[0].message.content)
# → "The weather in Kuala Lumpur is 28°C and sunny!"
```

## Complete Agent Loop

```python
import json
import os
from openai import OpenAI

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

# Define real tools
def get_weather(city: str) -> str:
    return f"28°C, Sunny in {city}"  # mock

def search_web(query: str) -> str:
    return f"Search results for '{query}': ..."  # mock

def calculate(expression: str) -> str:
    try:
        return str(eval(expression))
    except:
        return "Error: invalid expression"

# Tool registry
TOOLS_MAP = {
    "get_weather": get_weather,
    "search_web": search_web,
    "calculate": calculate,
}

# Tool definitions for the API
TOOLS = [
    {"type": "function", "function": {
        "name": "get_weather",
        "description": "Get weather for a city",
        "parameters": {"type": "object", "properties": {
            "city": {"type": "string"}
        }, "required": ["city"]}
    }},
    {"type": "function", "function": {
        "name": "search_web",
        "description": "Search the web for information",
        "parameters": {"type": "object", "properties": {
            "query": {"type": "string"}
        }, "required": ["query"]}
    }},
    {"type": "function", "function": {
        "name": "calculate",
        "description": "Evaluate a math expression",
        "parameters": {"type": "object", "properties": {
            "expression": {"type": "string"}
        }, "required": ["expression"]}
    }},
]

def agent_loop(user_message: str) -> str:
    messages = [
        {"role": "system", "content": "You are a helpful assistant with access to tools."},
        {"role": "user", "content": user_message}
    ]

    while True:
        response = client.chat.completions.create(
            model="gpt-4o",
            messages=messages,
            tools=TOOLS,
            tool_choice="auto",
        )

        message = response.choices[0].message

        # No more tool calls — return final answer
        if not message.tool_calls:
            return message.content

        # Execute all tool calls
        messages.append(message)

        for tool_call in message.tool_calls:
            fn_name = tool_call.function.name
            args = json.loads(tool_call.function.arguments)

            if fn_name in TOOLS_MAP:
                result = TOOLS_MAP[fn_name](**args)
            else:
                result = f"Error: unknown tool {fn_name}"

            messages.append({
                "role": "tool",
                "tool_call_id": tool_call.id,
                "content": result,
            })

# Use it
print(agent_loop("What's 15% of 340?"))
print(agent_loop("Weather in KL and Singapore?"))
```

## Anthropic Tool Use

```python
tools = [{
    "name": "get_weather",
    "description": "Get weather for a city",
    "input_schema": {
        "type": "object",
        "properties": {
            "city": {"type": "string", "description": "City name"}
        },
        "required": ["city"]
    }
}]

response = client.messages.create(
    model="claude-sonnet-4-6",
    max_tokens=1024,
    tools=tools,
    messages=[{"role": "user", "content": "What's the weather in KL?"}]
)

# Check for tool use
for block in response.content:
    if block.type == "tool_use":
        print(f"Tool: {block.name}, Input: {block.input}")
```

## Checklist

- [ ] Define a tool with proper JSON schema
- [ ] Send a message with tools and detect when model wants to call one
- [ ] Execute the function and return result to model
- [ ] Get the model's final response after tool execution
- [ ] Build a full agent loop that can call tools multiple times
- [ ] Test with a query that requires multiple tool calls
- [ ] Understand the difference between tool_choice: "auto" vs "required" vs "none"

## Next: Stage 3

[[../03-RAG/00-Overview|Stage 3: RAG →]]
