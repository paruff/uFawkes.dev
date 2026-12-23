---
name: issue-format
description: Format for GitHub issue descriptions and commit messages in uFawkes.dev. Use when filing an issue or writing a commit message.
license: MIT
compatibility: Claude Code, OpenCode
---

# Issue Format — uFawkes.dev

## GitHub issue description

When Planning agent creates a GitHub issue:

```
## Context
[One sentence: what page/component, what problem]

## Acceptance criteria
- [ ] Build passes (make build exits 0)
- [ ] [specific visual/content check]
- [ ] Review agent approved
- [ ] Commit on main

## File
`filename` — [exact location]

## Exact change
Find: [paste exact string]
Replace with: [paste exact replacement]

## Agent
Assign to: Build agent
Scope: fix([scope])
```

## Commit message format

```
{type}(scope): description (#issue-number)
```

Valid scopes:

```
index     obs       pipe      dora
sec       devx      learn     css
nav       includes  agents    skills
infra     docs
```

Examples:

```
fix(index): remove zero-star social proof badges (#3)
fix(css): append .dojo-callout styles to main.css (#5)
fix(obs): remove screenshot placeholder text (#6)
chore(infra): add MCP server config to opencode.json (#H)
```

One logical change per commit. No multi-file commits unless the files change atomically (e.g., adding an include + referencing it in the same layout — but this requires Planning agent approval).
