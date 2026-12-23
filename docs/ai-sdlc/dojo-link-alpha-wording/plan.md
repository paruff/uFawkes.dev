# Plan: repair the Dojo link, say Fawkes is Alpha, and let CI start

The Dojo's Pages address changed when its repo moved to the `uFawkes` org on
2026-12-22. GitHub doesn't redirect Pages URLs, so the navigation link was a 404
on every page. Separately, the site still called Fawkes pre-alpha after Alpha
shipped (paruff/fawkes#1808).

## Change

- Every use of the old Dojo address becomes `https://dojo.ufawkes.dev/`.
- The home page, `/fawkes/` and `/compatibility/` say Fawkes is Alpha and what
  that covers. The matrix row names the newest release.
- The five reusable workflow calls name `uFawkes/uFawkesPipe`. GitHub doesn't
  redirect these after a transfer, so `CI Pipeline` and `Main CI Guard` failed
  to start and the required Pre-flight check never reported on any PR.
- The Pipe hooks are pinned to the commit of uFawkes/uFawkesPipe#368, whose
  parity check accepts the new owner. Move the pin to the next Pipe tag once
  there is one.
- `ci-determinism-audit.sh` recognises calls under either owner.
- One test in `test-suite-status.sh` is written as `if`/`else`, which shfmt
  3.14 and 3.15 format the same way. The hook update in #289 brings 3.15.

## Verification Strategy

| Check                                 | How                                                                          |
| ------------------------------------- | ---------------------------------------------------------------------------- |
| The new address works                 | `curl -sI https://dojo.ufawkes.dev/` returns 200                             |
| No old address is left on the site    | `git grep 'paruff\.github\.io' -- ':!docs/ai-sdlc'` finds nothing            |
| No page calls Fawkes pre-alpha        | `git grep -i 'pre-alpha' -- ':!docs/ai-sdlc' ':!CHANGELOG.md'` finds nothing |
| The site builds and its links resolve | The `validate` check on the PR                                               |
| CI starts again                       | `Pre-flight / Pre-flight Checks` runs and passes on the PR                   |
| The audit sees both owners            | `bash scripts/test-ci-determinism-audit.sh`                                  |
