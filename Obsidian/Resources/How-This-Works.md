---
title: How This Vault Works
tags:
  - meta
  - workflow
---

# How This Vault Works

[[../00-Home|← Home]]

## Study Session Workflow

### During a Session
1. Ask Claude about any topic in the vault
2. Claude teaches it step by step, with Flutter-friendly analogies
3. Try the code examples in your terminal
4. Ask follow-up questions freely

### Ending a Session
Say any of these to trigger logging:
- **"session done"**
- **"log today"**
- **"that's enough for today"**

Claude will ask you 3 quick questions, then:
- Creates/updates `Daily-Notes/YYYY-MM-DD.md`
- Updates `Resources/Progress-Tracker.md`
- Ticks completed items in `Resources/Master-Checklist.md`

---

## File Structure

| File/Folder | Purpose |
|------------|---------|
| `00-Home.md` | Start here — links everything |
| `01-Foundations/` → `05-Advanced/` | Main learning notes |
| `Claude-Code-Deep-Dive/` | Track 2 — Claude Code book |
| `Daily-Notes/` | Auto-created after each session |
| `Resources/Master-Checklist.md` | 85-item progress list |
| `Resources/Progress-Tracker.md` | Stage progress + session log |
| `Templates/` | Note templates |

---

## Teaching Style

Claude adapts explanations to your background:
- Flutter concepts → Python/AI equivalents
- `Dio` → `httpx`, `Map` → `dict`, `StatefulWidget state` → `agent memory`
- Every concept gets a code example
- Every session ends with what to do next
