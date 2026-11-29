# Plan: status data in raw UTF-8

**Traces to:** paruff/uFawkes.dev#273 | **Status:** In review

Every deploy since 2026-11-23 fails at Build with Jekyll, so /status/ is stale.
`json.dump` escapes non-ASCII by default, and the 🪞 in a suite repo's
`board-mirror.yml` job name lands in `_data/ci_determinism.json` as the surrogate
pair `\ud83e\ude9e`. Jekyll reads `_data/*.json` with Psych, which rejects it.

| Step | What                                                                                                  |
| ---- | ----------------------------------------------------------------------------------------------------- |
| S1   | `ci-determinism-audit.sh`, `shift-left-audit.sh` and `live-checks.sh` write with `ensure_ascii=False` |
| S2   | They open the output with `encoding="utf-8"`, so the runner's locale can't change it                  |
| S3   | `suite-status.sh` is left as it is: it writes through `jq`, which already outputs raw UTF-8           |

## Verification Strategy

| Check                                     | How                                                                                         |
| ----------------------------------------- | ------------------------------------------------------------------------------------------- |
| The failure reproduces before the fix     | The generated `ci_determinism.json` fails in `ruby:3.3` Psych at line 87 col 11             |
| The fixed output parses where Jekyll runs | The regenerated file parses in `ruby:3.3` Psych and in Python `json`                        |
| The scripts still behave                  | `bash scripts/test-{ci-determinism-audit,live-checks,shift-left-audit,shift-left-drift}.sh` |
| /status/ updates                          | After merge, the Deploy run on main is green and /status/ shows the run's date              |
| Not covered yet                           | A fixture with an emoji in a test script, so a regression fails before deploy               |
