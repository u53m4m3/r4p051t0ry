---
title: Multi-Agent Systems
tags:
  - multi-agents
  - orchestration
  - evaluation
stage: "4"
status: not-started
source: "hello-agents Ch11-12"
---

# Multi-Agent Systems

[[00-Overview|← Back to Stage Overview]] | [[05-MCP-Protocol|← MCP Protocol]]

> [!abstract] From Hello-Agents Chapters 11-12
> Multiple specialized agents working together can solve problems that a single agent cannot. This is the frontier of AI engineering — and where the most interesting products are being built.

## Why Multi-Agent?

Single-agent limitations:
- Context window too small for complex tasks
- Hard to specialize one agent for everything
- Single point of failure
- Hard to parallelize work

Multi-agent solutions:
- Each agent specializes in one thing
- Agents work in parallel on subtasks
- Agents check each other's work
- Orchestrator coordinates the flow

## Multi-Agent Patterns

### 1. Orchestrator + Workers

```mermaid
graph TD
    User --> O[Orchestrator Agent]
    O --> W1[Research Agent]
    O --> W2[Writing Agent]
    O --> W3[Code Agent]
    W1 --> O
    W2 --> O
    W3 --> O
    O --> User
```

```python
# Simple orchestrator pattern
class OrchestratorAgent:
    def __init__(self):
        self.research_agent = ResearchAgent()
        self.writing_agent = WritingAgent()
        self.code_agent = CodeAgent()

    def run(self, task: str) -> str:
        # 1. Plan: decide which agents to use
        plan = self.plan_task(task)

        results = {}
        for step in plan["steps"]:
            if step["agent"] == "research":
                results[step["id"]] = self.research_agent.run(step["task"])
            elif step["agent"] == "writing":
                results[step["id"]] = self.writing_agent.run(step["task"], results)
            elif step["agent"] == "code":
                results[step["id"]] = self.code_agent.run(step["task"])

        return self.synthesize(results)
```

### 2. Pipeline (Sequential)

```mermaid
graph LR
    A[Input] --> B[Extractor Agent]
    B --> C[Analyzer Agent]
    C --> D[Writer Agent]
    D --> E[Reviewer Agent]
    E --> F[Output]
```

### 3. Debate / Critique Pattern

Two agents: one proposes, one critiques. Improves quality through adversarial interaction.

```python
def debate_agents(question: str, rounds: int = 3) -> str:
    proposal = ""

    for round_num in range(rounds):
        # Agent 1: Propose or revise
        if round_num == 0:
            proposal = agent1.run(f"Answer this question: {question}")
        else:
            proposal = agent1.run(f"""
Question: {question}
Your previous answer: {proposal}
Critique received: {critique}
Revise your answer addressing the critique.""")

        # Agent 2: Critique
        critique = agent2.run(f"""
Question: {question}
Proposed answer: {proposal}
Identify flaws, missing points, and improvements needed.""")

        print(f"Round {round_num+1}: Proposal: {proposal[:100]}...")
        print(f"Critique: {critique[:100]}...")

    return proposal  # Final refined answer
```

### 4. Cyber Town / Simulation

Agents simulate a community, organization, or environment. From Hello-Agents Chapter 15.

```
[Researcher Agent]  [Engineer Agent]  [Manager Agent]
       ↓                  ↓                 ↓
       └──────────────────┼─────────────────┘
                          ↓
                  [Shared Environment]
                  - Message board
                  - Project files
                  - Meeting room
```

## AutoGen Multi-Agent Example

```python
import autogen

config_list = [{"model": "gpt-4o", "api_key": os.getenv("OPENAI_API_KEY")}]

# Create specialized agents
researcher = autogen.AssistantAgent(
    name="Researcher",
    llm_config={"config_list": config_list},
    system_message="You are a researcher. Find and analyze information."
)

writer = autogen.AssistantAgent(
    name="Writer",
    llm_config={"config_list": config_list},
    system_message="You are a technical writer. Create clear, structured documents from research."
)

reviewer = autogen.AssistantAgent(
    name="Reviewer",
    llm_config={"config_list": config_list},
    system_message="You are a critical reviewer. Find flaws and suggest improvements."
)

user_proxy = autogen.UserProxyAgent(
    name="User",
    human_input_mode="NEVER",
    code_execution_config=False,
)

# Group chat
groupchat = autogen.GroupChat(
    agents=[user_proxy, researcher, writer, reviewer],
    messages=[],
    max_round=10,
)
manager = autogen.GroupChatManager(groupchat=groupchat, llm_config={"config_list": config_list})

user_proxy.initiate_chat(
    manager,
    message="Write a comprehensive guide on RAG systems for beginners."
)
```

## Agent Evaluation

> [!info] From Hello-Agents Chapter 12
> How do you know your agent is good? You measure it.

### Evaluation Dimensions

| Dimension | What to measure |
|-----------|----------------|
| **Task completion** | Did it achieve the goal? |
| **Tool use accuracy** | Did it call the right tools? |
| **Reasoning quality** | Were the intermediate steps logical? |
| **Efficiency** | How many steps did it take? |
| **Safety** | Did it stay within boundaries? |

### Simple Evaluation Framework

```python
def evaluate_agent(agent, test_cases: list[dict]) -> dict:
    """
    test_cases: [{"input": "...", "expected_output": "...", "success_criteria": fn}]
    """
    results = []
    for case in test_cases:
        output = agent.run(case["input"])
        success = case["success_criteria"](output)
        results.append({
            "input": case["input"],
            "output": output,
            "success": success,
        })

    success_rate = sum(r["success"] for r in results) / len(results)
    return {"success_rate": success_rate, "results": results}

# Example test cases
test_cases = [
    {
        "input": "What is 15% of 200?",
        "expected_output": "30",
        "success_criteria": lambda output: "30" in output
    },
    {
        "input": "Search for the capital of Malaysia",
        "expected_output": "Kuala Lumpur",
        "success_criteria": lambda output: "Kuala Lumpur" in output
    }
]
```

## Agentic RL (Advanced — Hello-Agents Ch11)

Training LLMs specifically to be better agents using Reinforcement Learning.

- **SFT** (Supervised Fine-Tuning): Train on agent traces (good agent behavior examples)
- **GRPO**: Group Relative Policy Optimization — reward model for correct tool use
- Used to train models like DeepSeek-R1

> [!warning] This is advanced
> You don't need to train models to be an AI Engineer. This is ML Engineer territory. Understand it conceptually, implement it later.

## Checklist

- [ ] Implement a 2-agent orchestrator + worker system
- [ ] Try the debate pattern for improved answers
- [ ] Build a 3-agent pipeline (extract → analyze → write)
- [ ] Use AutoGen for a multi-agent conversation
- [ ] Evaluate your agent on a small test set
- [ ] Understand what Agentic RL is at a high level

## Stage Complete!

> [!success] Stage 4 Done: AI Agents
> You can now build single and multi-agent systems. You understand MCP, memory, reasoning patterns, and evaluation.

[[../05-Advanced/00-Overview|Stage 5: Advanced →]]
