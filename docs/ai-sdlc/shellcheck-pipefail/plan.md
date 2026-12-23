# Plan: stop grep -q from turning a match into a miss

**Traces to:** paruff/uFawkes.dev#292 | **Status:** In review

shellcheck 0.12.0 (in the hook update #292) adds SC2337, which fails 12 lines in 7 scripts. Each pipes into `grep -q`
under `pipefail`. `grep -q` stops at the first match, the writer can then be killed for writing to a closed pipe, and
the pipeline reports failure although it matched.

One case shows up in practice: `run-unit-tests.sh` skips a suite when its file comes first in a list of thousands. The
secret scanner is not affected, because it checks one line at a time and `grep` reads a whole line before it matches.

| Step | What                                                                                         |
| ---- | -------------------------------------------------------------------------------------------- |
| S1   | Each line gives `grep` its input with `<<<` or `< <(...)`, so only `grep` decides the result |
| S2   | `test-run-unit-tests.sh` gains a case with 12,000 unrelated files after the matching one     |
| S3   | The hook versions stay as they are; #292 updates them once this is merged                    |

## Verification Strategy

| Check                     | How                                                                                 |
| ------------------------- | ----------------------------------------------------------------------------------- |
| The bug reproduces before | The new case in `test-run-unit-tests.sh` fails on the old `run-unit-tests.sh`       |
| No warning is left        | `git ls-files '*.sh' \| xargs shellcheck --severity=warning` with shellcheck 0.12.0 |
| The scripts still behave  | `bash scripts/run-unit-tests.sh` runs every suite                                   |
| The hook update can merge | Every hook passes with the versions from #292                                       |
| Not covered by a test     | `setup-suite-board.sh`: it changes the live board, so only its syntax is checked    |
