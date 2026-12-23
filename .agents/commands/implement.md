---
description: Execute the plan.md with verification checkpoints
agent: builder
---

Read `docs/ai-sdlc/<feature>/plan.md` first.
If missing, stop and instruct the user to run `/plan`.
Implement one phase at a time.
After each phase, run `/verify` gates.
Update the linked issue's status on the board (`AGENTS.md`, section 8).
Ask for checkpoint approval before proceeding.
