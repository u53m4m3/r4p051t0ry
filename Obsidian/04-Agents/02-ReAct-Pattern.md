---
title: ReAct & Reasoning Patterns
tags:
  - react
  - reasoning
  - patterns
  - agents
stage: "4"
status: not-started
source: "hello-agents Ch4-5"
---

# ReAct & Reasoning Patterns

[[00-Overview|← Back to Stage Overview]] | [[01-Agent-Basics|← Agent Basics]]

> [!abstract] From Hello-Agents Chapter 4
> Classic agent patterns define *how* an agent reasons and acts. Understanding these patterns helps you build better agents — and debug them when they fail.

## ReAct (Reason + Act)

The most important agent pattern. The agent alternates between thinking and doing.

```
Thought: I need to find the weather in KL
Action: search_weather(city="Kuala Lumpur")
Observation: 28°C, Sunny
Thought: I have the weather data. I can answer now.
Action: finish(answer="The weather in KL is 28°C and sunny")
```

### Implementation from Scratch

```python
import json
from openai import OpenAI

client = OpenAI()

# Tools
def search_weather(city: str) -> str:
    return f"28°C, Sunny in {city}"

def calculate(expression: str) -> str:
    return str(eval(expression))

TOOLS = {
    "search_weather": search_weather,
    "calculate": calculate,
}

TOOL_SCHEMAS = [
    {"type": "function", "function": {
        "name": "search_weather",
        "description": "Get current weather for a city",
        "parameters": {"type": "object", "properties": {
            "city": {"type": "string"}
        }, "required": ["city"]}
    }},
    {"type": "function", "function": {
        "name": "calculate",
        "description": "Evaluate a math expression",
        "parameters": {"type": "object", "properties": {
            "expression": {"type": "string"}
        }, "required": ["expression"]}
    }},
]

def react_agent(goal: str, max_steps: int = 10) -> str:
    """ReAct agent loop"""
    messages = [
        {"role": "system", "content": """You are a helpful agent.
Think step by step. Use tools when needed.
When you have the final answer, respond normally without calling any tool."""},
        {"role": "user", "content": goal}
    ]

    for step in range(max_steps):
        print(f"\n--- Step {step + 1} ---")

        response = client.chat.completions.create(
            model="gpt-4o",
            messages=messages,
            tools=TOOL_SCHEMAS,
            tool_choice="auto",
        )

        msg = response.choices[0].message

        # No tool calls = final answer
        if not msg.tool_calls:
            print(f"Final Answer: {msg.content}")
            return msg.content

        # Execute tool calls
        messages.append(msg)
        for tool_call in msg.tool_calls:
            fn_name = tool_call.function.name
            args = json.loads(tool_call.function.arguments)
            print(f"Calling: {fn_name}({args})")

            result = TOOLS[fn_name](**args) if fn_name in TOOLS else "Tool not found"
            print(f"Result: {result}")

            messages.append({
                "role": "tool",
                "tool_call_id": tool_call.id,
                "content": result,
            })

    return "Max steps reached without completing task"

# Test
react_agent("What is the weather in KL? Also, what is 15% of 340?")
```

## Plan-and-Solve Pattern

The agent first creates a complete plan, then executes each step.

```python
def plan_and_solve(goal: str) -> str:
    # Step 1: Generate a plan
    plan_response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{
            "role": "user",
            "content": f"""Create a step-by-step plan to accomplish this goal.
Return JSON: {{"steps": ["step 1", "step 2", ...]}}
Goal: {goal}"""
        }],
        response_format={"type": "json_object"},
    )
    plan = json.loads(plan_response.choices[0].message.content)
    steps = plan["steps"]
    print(f"Plan: {steps}")

    # Step 2: Execute each step
    results = []
    for i, step in enumerate(steps):
        print(f"\nExecuting step {i+1}: {step}")
        result = react_agent(step)  # Use ReAct for each step
        results.append({"step": step, "result": result})

    # Step 3: Synthesize final answer
    synthesis = client.chat.completions.create(
        model="gpt-4o",
        messages=[{
            "role": "user",
            "content": f"""Original goal: {goal}
Steps completed: {json.dumps(results, indent=2)}
Provide a comprehensive final answer."""
        }],
    )
    return synthesis.choices[0].message.content
```

## Reflection Pattern

The agent critiques and improves its own output.

```python
def reflection_agent(task: str, iterations: int = 2) -> str:
    # Initial attempt
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{"role": "user", "content": task}],
    )
    output = response.choices[0].message.content

    for i in range(iterations):
        # Reflect: critique the output
        critique = client.chat.completions.create(
            model="gpt-4o",
            messages=[{
                "role": "user",
                "content": f"""Review this output for the task: "{task}"
Output: {output}

Identify specific issues and how to fix them.
Be critical and specific."""
            }],
        )
        feedback = critique.choices[0].message.content
        print(f"\nReflection {i+1}: {feedback[:200]}...")

        # Revise: improve based on critique
        revision = client.chat.completions.create(
            model="gpt-4o",
            messages=[{
                "role": "user",
                "content": f"""Task: {task}
Previous output: {output}
Critique: {feedback}
Provide an improved version."""
            }],
        )
        output = revision.choices[0].message.content

    return output
```

## Low-Code Platforms (Know These)

> [!info] You don't always need to code from scratch
> These platforms let you build agents visually. Know them — you'll be asked about them in interviews.

| Platform | Strength | Use Case |
|---------|---------|---------|
| **Dify** | Open source, self-hostable, RAG built-in | Company knowledge bases |
| **Coze** | Easy to use, good marketplace | Quick prototypes |
| **n8n** | Best for automation/workflows | Data pipelines |
| **LangFlow** | Visual LangChain builder | Complex agent flows |
| **Flowise** | Similar to LangFlow | RAG + agents |

> [!tip] Flutter dev relevance
> Think of these like FlutterFlow — visual builders that get you 80% of the way. But as an engineer, you need to know the code underneath.

## Checklist

- [ ] Implement the ReAct loop from scratch (no framework)
- [ ] Trace through a ReAct loop step by step for a multi-step task
- [ ] Implement the Plan-and-Solve pattern
- [ ] Implement the Reflection pattern
- [ ] Try Dify or Coze — build a simple Q&A agent without coding
- [ ] Understand when each pattern is best suited

## Next

[[03-Frameworks|Agent Frameworks →]]
