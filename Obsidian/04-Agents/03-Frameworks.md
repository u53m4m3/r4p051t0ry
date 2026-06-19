---
title: Agent Frameworks
tags:
  - langchain
  - langgraph
  - autogen
  - frameworks
stage: "4"
status: not-started
source: "hello-agents Ch6-7"
---

# Agent Frameworks

[[00-Overview|← Back to Stage Overview]] | [[02-ReAct-Pattern|← ReAct Patterns]]

> [!abstract] From Hello-Agents Chapter 6-7
> Frameworks save time but add complexity. Learn them — but also know how to build without them. The best engineers can use frameworks AND understand what they're doing under the hood.

## Framework Landscape

```mermaid
graph TD
    A[Agent Frameworks] --> B[Orchestration\nLangChain / LlamaIndex]
    A --> C[Graph-based\nLangGraph / LangFlow]
    A --> D[Multi-Agent\nAutoGen / AgentScope]
    A --> E[Production\nCrewAI / Vertex AI]
    A --> F[Lightweight\nOpenAI AgentKit\nGoogle ADK]
```

## LangChain (The Foundation)

LangChain is the most widely used AI framework. Heavy, but you'll see it everywhere.

```bash
pip install langchain langchain-openai langchain-community
```

### Basic Agent with LangChain

```python
from langchain_openai import ChatOpenAI
from langchain.agents import AgentExecutor, create_tool_calling_agent
from langchain_core.tools import tool
from langchain_core.prompts import ChatPromptTemplate

llm = ChatOpenAI(model="gpt-4o", temperature=0)

# Define tools using decorator
@tool
def get_weather(city: str) -> str:
    """Get current weather for a city."""
    return f"28°C, Sunny in {city}"

@tool
def search_web(query: str) -> str:
    """Search the web for information."""
    return f"Search results for: {query}"

tools = [get_weather, search_web]

# Create prompt
prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a helpful assistant."),
    ("human", "{input}"),
    ("placeholder", "{agent_scratchpad}"),
])

# Create agent
agent = create_tool_calling_agent(llm, tools, prompt)
agent_executor = AgentExecutor(agent=agent, tools=tools, verbose=True)

# Run
result = agent_executor.invoke({"input": "What's the weather in KL?"})
print(result["output"])
```

## LangGraph (Stateful Agents — Important!)

LangGraph models agents as a graph with nodes and edges. Better for complex, multi-step agents.

```bash
pip install langgraph
```

```python
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, END
from langgraph.prebuilt import ToolNode
from langchain_core.messages import HumanMessage, AIMessage

# Define state
class AgentState(TypedDict):
    messages: list

# Define the reasoning node
def agent_node(state: AgentState) -> AgentState:
    llm = ChatOpenAI(model="gpt-4o").bind_tools(tools)
    response = llm.invoke(state["messages"])
    return {"messages": state["messages"] + [response]}

# Define routing logic
def should_continue(state: AgentState) -> str:
    last_message = state["messages"][-1]
    if hasattr(last_message, "tool_calls") and last_message.tool_calls:
        return "tools"  # Go to tool execution
    return END  # Done

# Build the graph
graph = StateGraph(AgentState)
graph.add_node("agent", agent_node)
graph.add_node("tools", ToolNode(tools))

graph.set_entry_point("agent")
graph.add_conditional_edges("agent", should_continue)
graph.add_edge("tools", "agent")  # After tools, go back to agent

app = graph.compile()

# Run
result = app.invoke({
    "messages": [HumanMessage(content="What's the weather in KL?")]
})
print(result["messages"][-1].content)
```

### Why LangGraph > LangChain AgentExecutor
- Explicit control over flow (not a black box)
- Supports cycles (agent can loop multiple times)
- Supports branching (different paths based on state)
- Better for multi-agent orchestration
- Checkpointing (pause and resume long tasks)

## AutoGen (Multi-Agent Conversations)

AutoGen lets multiple AI agents talk to each other to solve problems.

```bash
pip install pyautogen
```

```python
import autogen

# Configure LLM
config_list = [{"model": "gpt-4o", "api_key": os.getenv("OPENAI_API_KEY")}]
llm_config = {"config_list": config_list}

# Create agents
assistant = autogen.AssistantAgent(
    name="assistant",
    llm_config=llm_config,
    system_message="You are a helpful AI assistant."
)

user_proxy = autogen.UserProxyAgent(
    name="user_proxy",
    human_input_mode="NEVER",  # Fully automated
    max_consecutive_auto_reply=10,
    code_execution_config={"work_dir": "workspace", "use_docker": False},
)

# Start conversation
user_proxy.initiate_chat(
    assistant,
    message="Write a Python script that fetches weather data for 3 cities and plots a comparison chart."
)
```

## Build Your Own (No Framework)

> [!important] Hello-Agents Chapter 7
> The best way to truly understand agents is to build one from scratch. No LangChain. No LlamaIndex. Just Python + OpenAI API.

```python
import json
import os
from openai import OpenAI
from typing import Callable, Any

class MinimalAgent:
    """A minimal agent built from scratch"""

    def __init__(self, system_prompt: str, tools: dict[str, Callable]):
        self.client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))
        self.system_prompt = system_prompt
        self.tools = tools
        self.tool_schemas = self._build_schemas()
        self.messages = [{"role": "system", "content": system_prompt}]

    def _build_schemas(self) -> list[dict]:
        """Build tool schemas from function signatures"""
        schemas = []
        for name, fn in self.tools.items():
            import inspect
            sig = inspect.signature(fn)
            props = {}
            required = []
            for param_name, param in sig.parameters.items():
                props[param_name] = {"type": "string"}
                if param.default is inspect.Parameter.empty:
                    required.append(param_name)
            schemas.append({
                "type": "function",
                "function": {
                    "name": name,
                    "description": fn.__doc__ or "",
                    "parameters": {
                        "type": "object",
                        "properties": props,
                        "required": required
                    }
                }
            })
        return schemas

    def run(self, user_message: str, max_steps: int = 10) -> str:
        self.messages.append({"role": "user", "content": user_message})

        for _ in range(max_steps):
            response = self.client.chat.completions.create(
                model="gpt-4o",
                messages=self.messages,
                tools=self.tool_schemas if self.tools else None,
                tool_choice="auto" if self.tools else None,
            )

            msg = response.choices[0].message
            self.messages.append(msg)

            if not msg.tool_calls:
                return msg.content

            for tool_call in msg.tool_calls:
                fn_name = tool_call.function.name
                args = json.loads(tool_call.function.arguments)
                result = self.tools.get(fn_name, lambda **k: "Tool not found")(**args)
                self.messages.append({
                    "role": "tool",
                    "tool_call_id": tool_call.id,
                    "content": str(result),
                })

        return "Max steps reached"

# Usage
agent = MinimalAgent(
    system_prompt="You are a helpful research assistant.",
    tools={
        "search": lambda query: f"Results for {query}",
        "calculate": lambda expr: str(eval(expr)),
    }
)
print(agent.run("What is 15% of 2800?"))
```

## Framework Comparison

| Framework | Best For | Learning Curve | Production Ready |
|-----------|---------|---------------|-----------------|
| **LangChain** | Quick prototypes, many integrations | Medium | Yes |
| **LangGraph** | Complex stateful agents | Higher | Yes |
| **AutoGen** | Multi-agent conversations | Medium | Yes |
| **OpenAI Agents SDK** | OpenAI-native, simple | Low | Yes |
| **Claude Agent SDK** | Anthropic-native | Low | Yes |
| **From scratch** | Learning, full control | Low | Depends |

## Checklist

- [ ] Build a LangChain agent with 2 tools
- [ ] Build a LangGraph stateful agent with a loop
- [ ] Try AutoGen with 2 agents talking to each other
- [ ] Build a minimal agent from scratch (no framework)
- [ ] Compare: which approach felt most natural?

## Next

[[04-Memory-Context|Memory & Context Engineering →]]
