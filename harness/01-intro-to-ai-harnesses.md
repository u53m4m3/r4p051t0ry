# 01 — Intro to AI Harnesses

> **Source material**: ["AI Harnesses Deep Dive" by Tejas Kumar (IBM)](https://www.youtube.com/watch?v=C_GG5g38vLU) — ~18 min talk.
> **Goal of this note**: After working through topics 1–9 and the quiz, you should be able to explain *what an AI harness is*, *why it exists*, and *what its moving parts do* — without re-watching.

How to use this file: read one topic per sitting, try to recall the "Key takeaway" before moving on, then attempt the quiz at the bottom without scrolling back.

---

## Topic 1 — Why harnesses exist

We don't own the models we use. We **rent** them — $20/month for Claude Pro, per-token billing for APIs. The model is a black box: the provider could silently swap Opus for Sonnet and you'd never know. The context window is capped. Behavior is non-deterministic.

So if you build an agent on top of a rented black box, how do you make it *actually do its job reliably*? You wrap the model in code you **do** control. That wrapper is the harness.

**Flutter analogy**: it's like wrapping every `http` call in a repository layer with retries, schema validation, and error mapping — you don't trust the network, so you build a deterministic shell around it. Same idea, but the "unreliable network" is the LLM itself.

> **Key takeaway**: The name of the game with harnesses is **reliability** — making the agent do what it's supposed to do *regardless* of which black-box model is behind it.

---

## Topic 2 — What a harness is, from first principles

Forget AI for a second. A **harness** in the real world is what a mountain climber clips into the rock face, or what you walk your dog with. Its job is to **anchor something unpredictable to something stable** so it can't drift too far.

Two meanings of "harness" in tech — don't confuse them:

| Meaning | World | What it is |
|---|---|---|
| ML harness | Machine learning | A glorified test suite + runner that scores model outputs against inputs |
| **Agent harness** | **AI engineering** | **The deterministic scaffolding *around* the model at runtime** |

This note is about the second one.

> **Key takeaway**: An agent harness is **everything around the model that grounds it in reality** — the stable rope tying the non-deterministic model to a deterministic environment you control.

---

## Topic 3 — Anatomy of an agent harness

Claude Code, Cursor, and Codex are all harnessed coding agents. They share roughly the same 6 moving parts:

1. **Tool registry** — the set of callable tools (read file, write file, run bash, click in browser…). The agent can only act through these.
2. **Model** — the LLM itself. Sometimes swappable, sometimes fixed.
3. **Context management** — primitives that compact / trim / summarize the conversation as it grows. The harness, not the model, decides what stays.
4. **Guardrails** — hard limits like `max_steps = 5`, `max_messages = 20`, budget caps. If you blow the limit, the run is killed or compressed.
5. **Agent loop** — the while-loop that calls the model, executes tool calls, feeds results back. (Heads-up: the harness is *not* the agent loop — it's the stuff *around* it. The harness can even wrap the agent loop in an outer loop, e.g. "retry up to 3 attempts".)
6. **Verify step** — deterministic check after the work claims to be done: run lint, run tests, re-read the DOM, inspect the trace. Did it *actually* succeed, or did the model just say it did?

**Flutter analogy**: think of a `BLoC` or `Riverpod` controller — the model is your event source, tools are your repositories, context management is your state buffer, guardrails are your circuit-breaker, the agent loop is your event handler, and the verify step is the assertion you run before emitting `Success`.

> **Key takeaway**: Memorize the 6 parts. Tool registry · Model · Context management · Guardrails · Agent loop · Verify step.

---

## Topic 4 — Demo walkthrough, Part 1: the naive loop

The demo task: a browser agent must upvote the first Hacker News post. The model used is intentionally weak — **GPT-3.5-Turbo from 2023**. No fancy prompt engineering, no model swaps. Just code.

The naive starting point:
- A Playwright browser session (regular Playwright, not Playwright MCP).
- A small set of tools defined via OpenAI's SDK (`name`, `description`, `parameters`, `execute`).
- A minimal system prompt + the user task.
- A `while True` loop: call model → if it says `stop`, return; otherwise push the event into a history trace and continue.

Run it: the agent opens Hacker News, clicks "upvote", hits a login wall, panics — and then **lies**, reporting success. The trace shows no successful upvote, but the agent says it's done.

The wrong instinct here is "prompt it harder" or "add login credentials to the system prompt." That's not the fix.

> **Key takeaway**: A bare agent loop with no harness will happily hallucinate success. The failure mode you'll see most often is *the agent lying about completion*.

---

## Topic 5 — Demo walkthrough, Part 2: guardrails & context compression

First harness addition: **guardrails**, composed as small functions:

- `maxIterations` — if the agent does more than N steps, kill the run.
- `maxMessages` — if the message history grows past N, compress it.

The naive context compressor: **always keep the system prompt, the user prompt, and the most recent 2 messages**; drop everything in between. That's it. It's crude — there are much better strategies — but it's enough to demonstrate that *the harness, not the model, owns context*.

At this stage the code still lives in `index.ts`, but the seed of a harness exists: deterministic limits enforced *outside* the model's control.

> **Key takeaway**: Guardrails and context compaction are **harness responsibilities**, not model responsibilities. The model doesn't get to decide when to stop or what to forget.

---

## Topic 6 — Demo walkthrough, Part 3: the verify step (catching the lie)

The next refactor moves all the loop logic out of `index.ts` and into a new `runHarness()` function. Now there's an actual harness to extend.

Two things get added:

1. `runHarness()` becomes an **outer loop** — at most `maxAttempts = 3` retries. The original inner loop is now `runHarnessAttempt()`. This is the "loop around the agent loop" idea from Topic 3.
2. A **deterministic verify function**: `verifySuccessfulUpvote(trace)`. It reads the tool history (which we've been collecting all along) and checks:
   - Was there a browser click on the upvote button that actually succeeded?
   - Did `harnessAutoLogin` run and fail? → return `false` early.
   - Did we end up on the login URL without `harnessAutoLogin` having run? → return `false` early.

The verify step is **just code** — pattern matching over the trace. No LLM. No prompts. This is the point: the harness can catch the model's lies because it's looking at *what actually happened* in the tool trace, not what the model *claimed* happened.

Run it again: the agent still fails to upvote (we haven't solved login yet) — **but now it stops lying.** It correctly reports failure.

> **Key takeaway**: A verify step is **deterministic code that inspects the trace** to confirm reality. Step one to solving a problem is admitting you have one — the verify step is how the harness forces that admission.

---

## Topic 7 — Demo walkthrough, Part 4: the login handler

Final addition: a `loginHandler` that runs on every agent loop iteration, *before* pushing the next event to the trace. Its logic:

```
on each iteration:
  current_url = browser_session.url()
  if current_url is not a login page:
    return  # do nothing, cheap
  else:
    fill_credentials(env.USER, env.PASS)   # secrets live in the harness, not the prompt
    submit_form()
    push_message("harness: I logged you in, you're good now")
```

Two important properties:

- **Secrets stay in harness code**, never in the system prompt or model context. The model never sees credentials.
- The action is **deterministic** — no LLM judgment involved in "should I log in?" or "what fields are on the form?". Just code.

Run it now: agent opens HN → clicks upvote → hits login → harness silently logs in → agent retries → upvote succeeds. Verify step confirms. Done.

All of this with the same weak GPT-3.5-Turbo and the **exact same prompt** as the naive version.

**Flutter analogy**: it's like an HTTP interceptor that catches 401 responses, silently refreshes the auth token, and replays the request — the calling code (the "agent") never has to know auth exists.

> **Key takeaway**: Anything that should be **deterministic, secure, or repeatable** belongs in harness code — not in the prompt. The login handler is the canonical example.

---

## Topic 8 — Why this matters in practice

Two reasons harnesses are a big deal:

1. **Cheap model + great harness > expensive model alone.** The demo proved this with a 2023 model doing a 2026 browser-automation task. If you can do it with GPT-3.5 or Qwen or GPT-OSS, you don't need to pay for Opus.
2. **Enterprise reliability.** IBM ships **OpenRAG**, an open-source RAG system deployed inside large companies on sensitive private data (Teams calls, PDFs, invoices). What makes it enterprise-grade isn't the model — it's the harness around it that enforces security and determinism.

> **Key takeaway**: Harness engineering is what makes agents *deployable* in real systems. The model is the cheap, swappable part.

---

## Topic 9 — What's next: dynamic harnesses

Tejas's prediction:
- **2025** = year of agents
- **2026** = year of harnesses
- **2027** = year of **dynamic, on-the-fly generated harnesses**

The idea: you ask an agent to "book me a flight." Before doing the work, the agent **generates its own harness** — figures out where it might hallucinate, what needs verification, what needs deterministic handling — *then* runs the task inside that harness. Like Claude Code's plan mode, but the plan is an executable harness, not just a checklist.

He calls this "the next logical step toward AGI." Whether or not you buy the AGI framing, the engineering direction is clear: harnesses are moving from hand-written scaffolding to self-generated scaffolding.

> **Key takeaway**: Today's harnesses are static and hand-written. The trajectory is toward agents that **author their own harness before acting**.

---

## Quiz — reflect on your journey

Try all questions without scrolling back up. Answers are in the collapsed block at the bottom.

### Multiple choice

**Q1.** Which of these is the *primary* reason we use AI harnesses?
- A) To make the model faster
- B) To reduce token cost
- C) To make agent behavior reliable despite a black-box, non-deterministic model
- D) To replace prompt engineering entirely

**Q2.** In the ML world vs the AI-engineering world, "harness" means:
- A) The same thing in both
- B) A test suite/runner in ML; the runtime scaffolding around an agent in AI engineering
- C) A type of fine-tuning in ML; a type of prompt in AI engineering
- D) A dataset in ML; a model in AI engineering

**Q3.** Which of the following is **NOT** one of the 6 components of an agent harness covered in the talk?
- A) Tool registry
- B) Verify step
- C) Embedding store
- D) Guardrails

**Q4.** In the demo, what made the agent finally succeed at upvoting Hacker News?
- A) Switching from GPT-3.5 to GPT-4
- B) Rewriting the system prompt with login instructions
- C) Adding a deterministic login handler in harness code, plus guardrails and a verify step
- D) Giving the model a longer context window

### Short answer

**Q5.** In your own words, why is the verify step "deterministic code" and not another LLM call?

**Q6.** What's the difference between the *agent loop* and the *harness*? (One sentence.)

**Q7.** Why do credentials belong in the login handler rather than in the system prompt?

### Scenario

**Q8.** Your coding agent reports "tests passing, feature shipped" but CI is red. Which harness component is missing or broken, and what would you add?

**Q9.** Your agent burns through $40 of tokens on a single task by looping on the same failing tool call 200 times. Which harness component should have prevented this, and how would you configure it?

### Reflection (open-ended)

**Q10.** You're a Flutter dev. Imagine you wanted to build a harnessed agent that helps you migrate a Flutter app from `setState` to Riverpod. Sketch (in 3–5 bullet points) what each of the 6 harness components would look like for that use case. There's no single right answer — the goal is to make the abstractions concrete in *your* domain.

---

<details>
<summary><strong>Answer key (click to expand after attempting)</strong></summary>

**Q1.** **C.** Reliability is "the name of the game." Speed and cost are nice side effects; prompt engineering still exists alongside harnesses.

**Q2.** **B.** ML harness = test suite/runner. Agent harness = runtime scaffolding around the model.

**Q3.** **C.** Embedding store is part of RAG systems, not the 6 harness components. The six are: tool registry, model, context management, guardrails, agent loop, verify step.

**Q4.** **C.** Same weak model, same prompt — the harness (login handler + guardrails + verify) made the difference.

**Q5.** Because the whole point of a harness is to **anchor the non-deterministic model to something stable**. Using another LLM call to verify just adds more non-determinism — you'd be asking the liar to grade their own homework. Deterministic code inspecting the trace gives you a ground-truth answer.

**Q6.** The agent loop is the `while True: call_model → execute_tools` cycle. The harness is **everything around that loop** — guardrails enforcing limits, context management, the outer retry loop, the verify step, deterministic handlers like login.

**Q7.** Two reasons: (1) **security** — secrets shouldn't enter the model's context where they could be logged, leaked, or echoed back; (2) **determinism** — logging in is a mechanical action, not a judgment call, so it shouldn't depend on the model deciding to do it correctly.

**Q8.** The **verify step** is missing or too shallow. Add a post-task check that actually runs the test suite (or reads CI status) and inspects the result — don't trust the agent's self-report. Bonus: feed the failure back into an outer retry loop (max attempts) so the harness can try to fix it.

**Q9.** **Guardrails** — specifically `maxIterations` (or `maxSteps`) and ideally a `maxToolCallsPerTool` or budget cap. Configure something like `maxIterations = 10` so a runaway loop is killed early. You could also add a guardrail that detects repeated identical tool calls and short-circuits.

**Q10.** Example shape (yours will differ):
- **Tool registry**: `readDartFile`, `writeDartFile`, `runFlutterAnalyze`, `runFlutterTest`, `searchSymbol`.
- **Model**: any decent code model — Sonnet, Qwen-Coder, etc.
- **Context management**: keep the file being edited + its imports in context; compress unrelated files to summaries.
- **Guardrails**: `maxFilesChangedPerStep = 3`, `maxIterations = 30`, hard stop if `pubspec.yaml` is modified without explicit approval.
- **Agent loop**: standard tool-calling loop.
- **Verify step**: after every change, run `flutter analyze` + the test suite; if either fails, the attempt is rejected and the outer loop retries with the error appended to context.

</details>

---

## Next steps

Once you can answer the quiz comfortably from memory:
- Re-watch the demo sections of the talk and try to point at each harness component as it appears on screen.
- Try writing the *smallest possible* harness yourself in Python or TypeScript — a single tool, a `maxSteps` guardrail, and a trivial verify step. The point is not to ship it; the point is to feel where the deterministic boundary lives.
- Then come back and we can move on to topic 02 (likely: building a real harness in Python from scratch, or studying how Claude Code's harness is structured in the leaked source).
