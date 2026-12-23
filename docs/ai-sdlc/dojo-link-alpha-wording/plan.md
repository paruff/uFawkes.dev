# Plan: repair the Dojo link and say Fawkes is Alpha

The Dojo's Pages address changed when its repo moved to the `uFawkes` org on
2026-12-22. GitHub doesn't redirect Pages URLs, so the navigation link was a 404
on every page. Separately, the site still called Fawkes pre-alpha after Alpha
shipped (paruff/fawkes#1808).

## Change

- Every use of the old Dojo address becomes `https://dojo.ufawkes.dev/`.
- The home page, `/fawkes/` and `/compatibility/` say Fawkes is Alpha and what
  that covers. The matrix row names the newest release.

## Verification Strategy

| Check                                 | How                                                                          |
| ------------------------------------- | ---------------------------------------------------------------------------- |
| The new address works                 | `curl -sI https://dojo.ufawkes.dev/` returns 200                             |
| No old address is left on the site    | `git grep 'paruff\.github\.io' -- ':!docs/ai-sdlc'` finds nothing            |
| No page calls Fawkes pre-alpha        | `git grep -i 'pre-alpha' -- ':!docs/ai-sdlc' ':!CHANGELOG.md'` finds nothing |
| The site builds and its links resolve | The `validate` check on the PR                                               |
