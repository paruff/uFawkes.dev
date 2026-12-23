# Agent instructions: plan

The agent instructions had drifted from the repository. This change corrects
them and makes the layouts follow the Liquid rules. Pull request:
[#298](https://github.com/uFawkes/uFawkes.dev/pull/298). Related issue:
[#235](https://github.com/uFawkes/uFawkes.dev/issues/235).

## Scope

- `AGENTS.md`, `.agents/`: remove the retired tracker, use the org board, release
  through the release-please pull request, and say when to use each skill.
- `_layouts/default.html`, `_layouts/stack.html`: replace `unless` with an
  equivalent `if`. Pages without a `coming_soon` key must still show their
  content, so the test is `!= true`, not `== false`.

Out of scope: the other documents and `/status/` that still name Project #7.

## Verification Strategy

| Claim                                | Check                                                                           |
| ------------------------------------ | ------------------------------------------------------------------------------- |
| The layout change alters no page     | Build `main` and the branch with Ruby 3.3 and `diff -r` the two outputs         |
| Skill and command frontmatter parses | Load each file's frontmatter as YAML; each skill's `name` must match its folder |
| The harness links are intact         | `bash scripts/check-harness-parity.sh`                                          |
| The board commands work              | Run both `gh project item-list` queries from `AGENTS.md` section 8              |
| Nothing else broke                   | `make validate` and the pull request checks                                     |

Rollback: revert the pull request. No data or deployment settings change.
