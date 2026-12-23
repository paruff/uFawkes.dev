---
description: Run the weekly release checklist (triage, release PR, dev.to, LinkedIn, ufawkes.dev) and file the post-release DORA issue
agent: operator
---

# Release

> **Invoke when:** Tests passing + review approved on a releasable increment.
> **Cadence:** weekly (Thursday) or on a completed increment — not chosen by relevance.
> **DORA:** AI Capability 4: Strong version control practices + Core: Continuous Delivery
> **Token cost:** Low–Medium

This is a **command**, not a skill: it runs on a calendar, so it is invoked
deliberately (`/release`) rather than selected by skill relevance.

## Trigger Conditions

| Trigger               | Description                                                      |
| --------------------- | ---------------------------------------------------------------- |
| Weekly cadence        | Thursday: if increment is shippable, release it                  |
| Feature complete      | All acceptance criteria from discovery-brief.md met              |
| Hotfix                | Change failure rate event resolved, patch ready                  |
| Documentation release | No code change required — doc, Dojo lab, or decision post counts |

## Pre-conditions

- [ ] All tests passing (`test-report.md`: `status: pass`)
- [ ] Code review approved (`review-report.md`: `status: approved`)
- [ ] Evidence gate passed (`verification-report.md`: no `verified_false` claims)
- [ ] Cross-validation passed (`.agents/logs/cross-validation-report.md`: `status: pass`)
- [ ] Infra changes only: deployment readiness confirmed by the human releaser — no `delivery` agent or skill exists in this repository, so this is a human check by design
- [ ] CHANGELOG.md exists in the target repo
- [ ] `gh` CLI authenticated: `gh auth status`
- [ ] Target repo and version confirmed: `REPO=uFawkes/REPO_NAME`, `VERSION=v0.x.y`

## Purpose

Make "one new thing a week" a checklist execution, not a creative decision each time.
Source material is written once (README "What This Is" + "Status" sections) and
reformatted four times: CHANGELOG entry, GitHub Release notes, dev.to post, LinkedIn post.
The fifth output — ufawkes.dev stack page update — is a one-line front matter change.

## Write-Once, Ship-Four-Times Pattern

```
README "Status" + "What This Is"
    │
    ├─→ CHANGELOG entry and GitHub Release notes (written by release-please)
    │
    ├─→ dev.to post (Why→What→How→Proof→Next structure, 400-800 words)
    │
    └─→ LinkedIn post (hook + 3 paragraphs, max 200 words)
         └─→ ufawkes.dev stack page (one-line front matter: latest_version, coming_soon)
```

## Semver Decision Table

| Change type                                            | Bump           | Example                                  |
| ------------------------------------------------------ | -------------- | ---------------------------------------- |
| Breaking change to public API or golden path interface | MAJOR (v1.0.0) | Removing a supported config key          |
| New capability, backward compatible                    | MINOR (v0.x.0) | Adding a new Grafana dashboard           |
| Bug fix, doc update, dependency update                 | PATCH (v0.x.y) | Fixing a broken healthcheck              |
| Documentation only, no behavior change                 | PATCH          | README update, CONTRIBUTING.md filled in |

release-please picks the bump from the commit types and each repo's
`release-please-config.json`. Use this table to check its choice. When in doubt,
PATCH. Never hold a PATCH for a MINOR.

## Release Checklist

### Phase 1 — Triage (10 min)

```bash
# List open issues, check for blockers
gh issue list --repo uFawkes/REPO_NAME --state open \
  --json number,title,labels \
  --jq '.[] | "\(.number): \(.title) [\(.labels[].name // "unlabeled")]"'

# Label blockers — STOP if any found, resolve first
gh issue edit ISSUE_NUMBER --repo uFawkes/REPO_NAME --add-label "release-blocker"

# Label future work
gh issue edit ISSUE_NUMBER --repo uFawkes/REPO_NAME --add-label "v0.2"
gh issue edit ISSUE_NUMBER --repo uFawkes/REPO_NAME --add-label "later"
```

**Gate:** If any `release-blocker` issues remain open, do not proceed. Resolve or
defer them first. A release with known blockers is not a release.

### Phase 2 — Document (15 min)

release-please writes `CHANGELOG.md` from the commits, so don't edit it by hand.
If the README "Status" section or a placeholder `CONTRIBUTING.md` needs work, fix
it on a branch and open a PR.

```bash
# Check CONTRIBUTING.md is not a placeholder
grep -q "\[Add contribution" CONTRIBUTING.md && \
  echo "WARNING: CONTRIBUTING.md is still a placeholder — fill it before release"
```

### Phase 3 — Publish through the release PR (10 min)

Every suite repo runs release-please. It keeps a release PR open with the version
bump and the CHANGELOG entry; merging that PR creates the tag and the GitHub
Release. Don't tag, run `gh release create`, or push to `main`.

```bash
export REPO="uFawkes/REPO_NAME"

# Find the release PR, then check its version, CHANGELOG and checks
gh pr list --repo "${REPO}" --state open --search '"chore(main): release" in:title' \
  --json number,title,url
gh pr diff PR_NUMBER --repo "${REPO}"
gh pr checks PR_NUMBER --repo "${REPO}"
```

**Gate:** stop here and ask a human to merge the release PR. After the merge,
confirm the release exists:

```bash
export VERSION="v0.x.y" # from the release PR title
gh release view "${VERSION}" --repo "${REPO}"
```

### Phase 4 — dev.to post draft (20 min)

Structure (Why→What→How→Proof→Next):

```markdown
---
title: "[REPO_NAME] VERSION: SUMMARY"
published: false
tags: devops, platform-engineering, dora, opensource
---

## Why

[1 paragraph: what problem this solves. Use the JTBD statement from discovery-brief.md.
Who has this problem? Why does it matter now?]

## What

[1 paragraph: what shipped in this release. Not a feature list — a capability statement.
What can you do now that you couldn't do before?]

## How

[2-3 paragraphs or a short code block: the key implementation decision or the quick start.
For a tooling release: `docker compose up` and what you see.
For a skill release: the load trigger and example output.]

## Proof

[1 paragraph or screenshot description: evidence it works.
Reference the test suite, CI badge, or a DORA metric that improved.]

## What's Next

[3-5 bullet points: next release scope, open issues, how to contribute.
End with a link to the GitHub repo and ufawkes.dev stack page.]
```

### Phase 5 — LinkedIn post draft (10 min)

```
Hook sentence (grab attention — a question, a number, or a counterintuitive claim)

Paragraph 1: The problem (2-3 sentences)
Paragraph 2: What shipped (2-3 sentences, no jargon)
Paragraph 3: Why it matters + call to action (1-2 sentences + link)

Max 200 words. No bullet points in LinkedIn posts — they read as lists, not stories.
Tags: #devops #platformengineering #dora #opensource #developerexperience
```

### Phase 6 — ufawkes.dev stack page (5 min)

In the uFawkes.dev repo, update the front matter of `STACK_NAME/index.md` (for
example `obs/index.md`) on a branch:

```bash
git checkout -b docs/STACK_NAME-release
# Set in STACK_NAME/index.md:
#   coming_soon: false
#   latest_version: v0.x.y
#   release_date: YYYY-MM-DD
git add STACK_NAME/index.md
git commit -m "docs(STACK_NAME): update stack page for ${VERSION} release"
git push -u origin docs/STACK_NAME-release
gh pr create
```

## Minimum Shippable Increment Rule

| If...                             | Then the release is...                                              |
| --------------------------------- | ------------------------------------------------------------------- |
| Code change merged and tests pass | Feature/fix release                                                 |
| Docs updated but no code change   | Documentation release (still publish)                               |
| No code or docs ready             | Decision post ("Why we chose X") — still publish to dev.to/LinkedIn |
| Nothing ready at all              | Skip the week                                                       |

The weekly cadence is the publishing rhythm. Missing one week is fine.
Missing three in a row signals a planning problem — file an issue.

## Output Format

```json
{
  "skill": "release",
  "repo": "uFawkes/REPO_NAME",
  "version": "v0.x.y",
  "summary": "string",
  "blockers_resolved": true,
  "changelog_updated": true,
  "tag_pushed": true,
  "github_release_url": "https://github.com/uFawkes/REPO/releases/tag/v0.x.y",
  "devto_draft_path": "drafts/devto-YYYY-MM-DD.md",
  "linkedin_draft_path": "drafts/linkedin-YYYY-MM-DD.md",
  "ufawkes_dev_updated": true,
  "contributing_placeholder": false,
  "next_version_suggested": "v0.x+1.0"
}
```

---

## Hand off to measure

After the release skill's checklist completes, file an issue in
`uFawkes/uFawkesObs`, which owns `/measure`:
`"measure: track DORA metrics for vVERSION post-release"`, labeled `dora`.
This cross-agent handoff is this agent's own responsibility, not the skill's.

## Output Format

```json
{
  "agent": "release",
  "status": "complete | blocked | partial",
  "repo": "uFawkes/REPO_NAME",
  "version": "v0.x.y",
  "blockers_found": 0,
  "changelog_updated": true,
  "tag_pushed": true,
  "github_release_url": "https://github.com/uFawkes/REPO/releases/tag/v0.x.y",
  "devto_draft": "path/to/draft.md",
  "linkedin_draft": "path/to/linkedin-draft.md",
  "ufawkes_dev_updated": true,
  "measure_issue_filed": 42,
  "next_version_suggested": "v0.x+1.0"
}
```

## Success Criteria

- [ ] All `release` skill success criteria met (blockers resolved, CHANGELOG,
      tag/release published, dev.to + LinkedIn drafts, ufawkes.dev updated)
- [ ] `/measure` issue filed
