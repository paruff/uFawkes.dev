---
name: planning-workflow
description: Prioritization framework (P0 to P3) and success criteria for uFawkes.dev work. Use when ranking or sequencing issues.
license: MIT
compatibility: Claude Code, OpenCode
---

# Planning Workflow

## Prioritization framework

### P0 — Broken (fix immediately, before any other work)

Trust-damaging content that is live on the site right now.
Examples: zero-star badges, "Screenshot placeholder" text, raw Liquid rendering as text.

### P1 — Conversion (fix this sprint)

Blocks the primary visitor action. A Builder or Operator cannot complete their journey.
Examples: no CTA above fold, buried quick start, broken cross-links.

### P2 — Quality (fix next sprint)

Weakens credibility or comprehension. Visitor can still act but leaves with less confidence.
Examples: generic meta descriptions, stub content, repeated "coming soon" notices.

### P3 — Polish (deferred)

Minor improvements. No visitor impact, just cleaner.
Examples: section label tweaks, formatting consistency.

## Success criteria per issue

An issue is done when:

1. Build passes (`make build` exits 0)
2. Review agent has approved
3. Commit is on `main` (merged)
4. Live site reflects the change (within GitHub Pages deploy time, ~2 min)
