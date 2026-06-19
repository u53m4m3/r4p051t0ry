---
title: MCP Protocol
tags:
  - mcp
  - protocol
  - tools
stage: "4"
status: not-started
source: "hello-agents Ch10 + roadmap.sh"
---

# MCP Protocol

[[00-Overview|← Back to Stage Overview]] | [[04-Memory-Context|← Memory & Context]]

> [!abstract] Why MCP matters
> Before MCP, every AI tool had its own way to connect to external systems. MCP (Model Context Protocol) standardizes this — like USB-C for AI tools. Launched by Anthropic, it's quickly becoming the industry standard.

## What is MCP?

**Model Context Protocol (MCP)** is an open standard that lets AI models connect to tools, data sources, and services in a consistent way.

```mermaid
graph LR
    subgraph Before MCP
        A1[Claude] -->|custom integration| T1[Tool A]
        A2[GPT-4] -->|different custom| T1
        A1 -->|another custom| T2[Tool B]
    end

    subgraph With MCP
        B1[Claude] -->|MCP| S1[MCP Server A]
        B2[GPT-4] -->|MCP| S1
        B3[Any LLM] -->|MCP| S2[MCP Server B]
        S1 --> T3[Tool A]
        S2 --> T4[Tool B]
    end
```

### The Three MCP Roles

| Role | Description | Example |
|------|------------|---------|
| **MCP Host** | The AI application | Claude Desktop, your app |
| **MCP Client** | Built into the host, manages connections | Claude Code's MCP client |
| **MCP Server** | Exposes tools/resources | File system, GitHub, database |

## MCP Architecture

```mermaid
sequenceDiagram
    participant User
    participant Host as MCP Host\n(Your App)
    participant Client as MCP Client
    participant Server as MCP Server

    User->>Host: Ask a question
    Host->>Client: Query available tools
    Client->>Server: list_tools()
    Server->>Client: [tool1, tool2, ...]
    Client->>Host: Tools available
    Host->>Client: Call tool1(args)
    Client->>Server: call_tool("tool1", args)
    Server->>Client: result
    Client->>Host: result
    Host->>User: Answer using result
```

## Transport Layer

MCP supports two transport methods:

| Transport | Use Case |
|-----------|---------|
| **stdio** | Local MCP servers (same machine) |
| **HTTP/SSE** | Remote MCP servers (over network) |

## Building an MCP Server

```bash
pip install mcp
```

```python
# weather_server.py — A simple MCP server
from mcp.server import Server
from mcp.server.models import InitializationOptions
from mcp.server.stdio import stdio_server
from mcp import types
import asyncio

server = Server("weather-server")

@server.list_tools()
async def handle_list_tools() -> list[types.Tool]:
    """List available tools"""
    return [
        types.Tool(
            name="get_weather",
            description="Get current weather for a city",
            inputSchema={
                "type": "object",
                "properties": {
                    "city": {
                        "type": "string",
                        "description": "The city name"
                    }
                },
                "required": ["city"]
            }
        )
    ]

@server.call_tool()
async def handle_call_tool(name: str, arguments: dict) -> list[types.TextContent]:
    """Execute a tool"""
    if name == "get_weather":
        city = arguments.get("city", "Unknown")
        # In real life: call a weather API
        weather = f"28°C, Sunny in {city}"
        return [types.TextContent(type="text", text=weather)]

    raise ValueError(f"Unknown tool: {name}")

async def main():
    async with stdio_server() as (read_stream, write_stream):
        await server.run(
            read_stream,
            write_stream,
            InitializationOptions(
                server_name="weather-server",
                server_version="1.0.0",
            )
        )

if __name__ == "__main__":
    asyncio.run(main())
```

## Connecting to MCP from Your App

```python
# mcp_client_example.py
from anthropic import Anthropic
import subprocess, json

# Start the MCP server as a subprocess
server_process = subprocess.Popen(
    ["python", "weather_server.py"],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
)

# In practice, use the MCP SDK for proper client handling
# This is a simplified illustration

client = Anthropic()

# Use Claude with MCP tools
response = client.messages.create(
    model="claude-sonnet-4-6",
    max_tokens=1024,
    tools=[{
        "name": "get_weather",
        "description": "Get weather via MCP server",
        "input_schema": {
            "type": "object",
            "properties": {"city": {"type": "string"}},
            "required": ["city"]
        }
    }],
    messages=[{"role": "user", "content": "What's the weather in KL?"}]
)
```

## Using Claude Desktop with MCP

Claude Desktop natively supports MCP. Configure it:

```json
// ~/.config/claude/claude_desktop_config.json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/Users/home/Documents"]
    },
    "weather": {
      "command": "python",
      "args": ["/path/to/weather_server.py"]
    }
  }
}
```

## Other Protocols

| Protocol | Description | Use Case |
|---------|-------------|---------|
| **MCP** | Model ↔ Tool connectivity | Tools, data sources, APIs |
| **A2A** (Agent-to-Agent) | Agent ↔ Agent communication | Multi-agent systems |
| **ANP** (Agent Network Protocol) | Decentralized agent networks | Agent discovery, routing |

> [!info] Focus on MCP first
> A2A and ANP are newer and less stable. MCP is the one you need to know for 2025/2026.

## Checklist

- [ ] Explain what MCP is and why it was created
- [ ] Know the three roles: Host, Client, Server
- [ ] Build a simple MCP server with one tool
- [ ] Connect Claude Desktop to your MCP server
- [ ] Understand stdio vs HTTP transport
- [ ] Know what A2A is at a high level

## Next

[[06-Multi-Agents|Multi-Agent Systems →]]
