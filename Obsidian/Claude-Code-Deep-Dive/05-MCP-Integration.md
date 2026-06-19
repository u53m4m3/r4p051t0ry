---
title: Ch5 — MCP Integration
tags:
  - claude-code
  - mcp
  - tools
  - protocol
---

# Chapter 5: MCP Integration

[[00-Overview|← Book Overview]] | [[04-Context-Memory|← Ch4]]

> [!abstract] The Big Lesson
> Claude Code is both an MCP client AND an MCP server. This dual-mode design is the future of AI interoperability. Understanding how Claude Code implements MCP shows you exactly how to build production MCP integrations.

## Claude Code as MCP Client

Claude Code connects to external MCP servers to consume their tools.

```typescript
// src/services/mcp/ — MCP client implementation
class MCPManager {
  private connections: Map<string, MCPServerConnection> = new Map()

  // Connect to an MCP server
  async connect(serverConfig: MCPServerConfig): Promise<void> {
    const transport = serverConfig.type === 'stdio'
      ? new StdioTransport(serverConfig.command, serverConfig.args)
      : new SSETransport(serverConfig.url)

    const client = new MCPClient()
    await client.connect(transport)

    // Discover all tools the server provides
    const tools = await client.listTools()
    this.connections.set(serverConfig.name, { client, tools })
  }

  // Get all tools from all connected servers
  getAllTools(): MCPTool[] {
    return Array.from(this.connections.values())
      .flatMap(conn => conn.tools)
  }
}
```

## Dynamic Tool Discovery

One of Claude Code's most powerful features: tools discovered at runtime, not hardcoded.

```typescript
// src/tools/ToolSearch/ToolSearchTool.ts (simplified)
// This tool lets the LLM search for available tools at runtime!
export const ToolSearchTool = buildTool({
  name: 'ToolSearch',
  description: 'Search for available tools matching a query',

  inputSchema: z.object({
    query: z.string().describe('What kind of tool are you looking for?'),
    max_results: z.number().default(5),
  }),

  async call(input, context) {
    // Search through all registered MCP tools
    const allTools = context.mcpManager.getAllTools()
    const matches = fuzzySearch(allTools, input.query, input.max_results)

    return {
      data: matches.map(t => ({
        name: t.name,
        description: t.description,
        server: t.serverName,
      }))
    }
  }
})
```

> [!important] AI Engineering Lesson #15: Dynamic Tool Discovery
> Hardcoding tools limits your agent. Dynamic discovery lets it find and use tools it wasn't explicitly programmed to know about. This is how you build truly extensible agents.

## Claude Code as MCP Server

Claude Code can EXPOSE its own capabilities as an MCP server, so other AI tools can use it.

```typescript
// src/entrypoints/mcp.ts — MCP server mode
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js'
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js'

const server = new McpServer({
  name: 'claude-code',
  version: '1.0.0',
})

// Register Claude Code's capabilities as MCP tools
server.tool(
  'bash',
  'Execute a shell command',
  { command: z.string() },
  async ({ command }) => {
    const result = await exec(command)
    return { content: [{ type: 'text', text: result.stdout }] }
  }
)

server.tool('file_read', ...)
server.tool('file_edit', ...)
server.tool('glob', ...)
server.tool('grep', ...)

const transport = new StdioServerTransport()
await server.connect(transport)
```

> [!important] AI Engineering Lesson #16: Build Your Tools as MCP Servers
> If you build your tools as MCP servers, they become instantly usable by:
> - Claude Desktop
> - Claude Code
> - Any MCP-compatible AI tool
>
> This is the "USB-C for AI" promise. Build once, use everywhere.

## MCPTool — The Universal Adapter

```typescript
// src/tools/MCPTool/MCPTool.ts (simplified)
// This single tool can invoke ANY MCP server tool
export const MCPTool = buildTool({
  name: 'mcp__<serverName>__<toolName>',  // Dynamic naming!

  async call(input, context) {
    const { serverName, toolName, arguments: args } = input

    const connection = context.mcpManager.getConnection(serverName)
    if (!connection) throw new Error(`MCP server "${serverName}" not connected`)

    // Forward the call to the MCP server
    const result = await connection.client.callTool({
      name: toolName,
      arguments: args,
    })

    return { data: result }
  }
})
```

## MCP Server Approval Flow

```typescript
// src/services/mcpServerApproval.tsx
// Before using a new MCP server, user must approve it
async function approveMCPServer(server: MCPServerConfig): Promise<boolean> {
  // 1. Show server details to user
  displayServerInfo(server)

  // 2. Show what tools it exposes
  const tools = await server.listTools()
  displayTools(tools)

  // 3. Ask for approval
  const approved = await askUser(`Allow connection to "${server.name}"?`)

  if (approved) {
    saveApprovedServer(server)
  }

  return approved
}
```

> [!important] AI Engineering Lesson #17: Always get approval for new MCP servers
> Never silently connect to MCP servers. Show the user:
> - What server is being connected to
> - What tools it exposes
> - What permissions it needs
> This builds trust and prevents security issues.

## Building an MCP Server (Production Pattern)

```typescript
// A production-quality MCP server from Claude Code patterns
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js'
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js'
import { z } from 'zod'

const server = new McpServer({
  name: 'my-tools',
  version: '1.0.0',
})

// Tool 1: Search your knowledge base
server.tool(
  'search_kb',
  'Search the knowledge base for relevant documents',
  {
    query: z.string().describe('Search query'),
    max_results: z.number().int().min(1).max(20).default(5).describe('Max results'),
  },
  async ({ query, max_results }) => {
    const results = await searchVectorDB(query, max_results)
    return {
      content: results.map(r => ({
        type: 'text' as const,
        text: `[Score: ${r.score.toFixed(3)}] ${r.content}\nSource: ${r.source}`,
      }))
    }
  }
)

// Tool 2: Execute safe database queries
server.tool(
  'query_db',
  'Execute a read-only SQL query',
  {
    sql: z.string().describe('SELECT query to execute'),
  },
  async ({ sql }) => {
    // Validate it's read-only
    if (!sql.trim().toLowerCase().startsWith('select')) {
      return { content: [{ type: 'text', text: 'Error: Only SELECT queries allowed' }] }
    }

    const rows = await db.query(sql)
    return {
      content: [{ type: 'text', text: JSON.stringify(rows, null, 2) }]
    }
  }
)

// Start the server
const transport = new StdioServerTransport()
await server.connect(transport)
console.error('MCP server running')
```

## MCP Resources (Not Just Tools)

MCP also exposes "resources" — files, data, configs that the AI can read.

```typescript
// Register resources in your MCP server
server.resource(
  'project-docs',
  'docs://',
  async (uri) => {
    const path = uri.replace('docs://', './docs/')
    const content = await fs.readFile(path, 'utf-8')
    return {
      contents: [{ uri, mimeType: 'text/markdown', text: content }]
    }
  }
)
```

## Key Takeaways

1. **Dual mode**: Build tools as MCP servers — usable as both standalone and embedded
2. **Dynamic discovery**: ToolSearchTool pattern lets agents find unknown tools at runtime
3. **Universal adapter**: MCPTool is a single tool that can call anything
4. **Approval flow**: Always get user approval before connecting new MCP servers
5. **Resources + Tools**: MCP exposes both — tools for actions, resources for data

## Files to Read

- `src/services/mcp/` — MCP client implementation
- `src/entrypoints/mcp.ts` — MCP server mode
- `src/tools/MCPTool/` — Universal MCP tool adapter
- `src/tools/ToolSearch/` — Dynamic tool discovery
- `mcp-server/` — Standalone MCP server for this repo

## Next

[[06-Security-Permissions|Chapter 6: Security & Permissions →]]
