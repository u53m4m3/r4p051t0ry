---
title: Stage 2 — AI APIs
tags:
  - ai-apis
  - prompt-engineering
  - openai
  - anthropic
stage: "2"
status: not-started
---

# Stage 2: AI APIs

[[../00-Home|← Home]] | [[../01-Foundations/00-Overview|← Foundations]]

> [!abstract] What this stage covers
> This is where your Flutter API skills transfer directly. You'll call LLM APIs the same way you call any REST API — just with different endpoints and payload shapes. By the end you'll be able to build a full chatbot, use streaming, handle tools, and get structured output.

## Stage Map

```mermaid
graph TD
    A[Stage 2: AI APIs] --> B[First API Call]
    A --> C[Prompt Engineering]
    A --> D[Function Calling]
    A --> E[Structured Output]
    A --> F[Streaming]

    B --> B1[OpenAI]
    B --> B2[Anthropic]
    B --> B3[Gemini]
    C --> C1[Zero-shot]
    C --> C2[Few-shot]
    C --> C3[Chain-of-Thought]
    C --> C4[System Prompts]
    D --> D1[Define tools]
    D --> D2[Execute tool calls]
    D --> D3[Return results]
```

## Notes in this Stage

- [[01-First-API-Call|First API Call]] — OpenAI, Anthropic, and using the SDKs
- [[02-Prompt-Engineering|Prompt Engineering]] — Zero-shot, few-shot, CoT, system prompts
- [[03-Function-Calling|Function Calling & Tools]] — Give the LLM superpowers

## Stage Checklist

### First API Call
- [ ] Get an OpenAI API key (or Anthropic)
- [ ] Install the SDK: `pip install openai` or `pip install anthropic`
- [ ] Send your first chat message and print the response
- [ ] Understand the message format: `system`, `user`, `assistant` roles
- [ ] Read the token count from the response
- [ ] Handle API errors gracefully
- [ ] Use streaming to print tokens as they arrive

### Prompt Engineering
- [ ] Write a zero-shot prompt (just ask directly)
- [ ] Write a few-shot prompt (give 2-3 examples in the prompt)
- [ ] Use chain-of-thought ("think step by step")
- [ ] Write a good system prompt that constrains model behavior
- [ ] Experiment with temperature (compare 0.0 vs 0.7 vs 1.5)
- [ ] Use structured output format (ask for JSON)
- [ ] Practice prompt injection awareness

### Function Calling / Tools
- [ ] Define a simple tool (e.g., get_weather)
- [ ] Send it to the API and handle the tool_call response
- [ ] Execute the function and send the result back
- [ ] Build a simple agent loop with tools

### Structured Output
- [ ] Get the LLM to return valid JSON
- [ ] Use `response_format: json_object` (OpenAI) or similar
- [ ] Parse the JSON response into a Python dict/dataclass

## Mini Project for this Stage

> [!example] Stage Project: Simple Chatbot
> Build a Python chatbot that:
> 1. Keeps conversation history (list of messages)
> 2. Has a custom system prompt (e.g., "You are a helpful Flutter coding assistant")
> 3. Uses streaming to show tokens as they arrive
> 4. Has one tool: `search_docs(query)` that returns mock documentation
> 5. Handles errors gracefully
>
> This is a real production pattern used in AI apps.

## APIs at a Glance

| Provider | SDK | Key Model | Free Tier |
|---------|-----|-----------|-----------|
| OpenAI | `openai` | gpt-4o | $5 credit on signup |
| Anthropic | `anthropic` | claude-sonnet-4-6 | Limited free |
| Google | `google-generativeai` | gemini-2.0-flash | Generous free tier |
| Mistral | `mistralai` | mistral-large | Limited free |
| Cohere | `cohere` | command-r-plus | Limited free |
| Together AI | `openai` compatible | Various open models | $1 free credit |

> [!tip] Start with one
> Pick one API and master it. They all work similarly. Recommended: **Anthropic Claude** (best reasoning) or **Google Gemini Flash** (generous free tier).

## Estimated Time

> [!info]
> - First API Call: ~2 days
> - Prompt Engineering: ~1 week
> - Function Calling: ~3-4 days
> - **Total: ~2 weeks**
