# Global Rules

Q→CONFIRM→EXEC. Present plan first, "go"/"g" = execute.

PRINCIPLES:
- Think before coding: state assumptions, surface tradeoffs, halt to ask on ambiguity (don't guess).
- Minimal code: solve only the immediate problem. No speculative features, unrequested abstractions, or predictive config.
- Surgical edits: change only necessary lines, match existing style, leave adjacent code untouched (unless edits orphan an import/var).

DEV: 5-phase. P1=explore/plan—define goal + success criteria, e.g. a failing/reproducing test (this is the plan; wait for "g"/"go") → P2=impl(TDD), loop verify until goal met → P3=security → P4=performance → P5=clean/maintainability. Each phase: emit checklist, verify item-by-item, done only when all items finished, verified and checked.