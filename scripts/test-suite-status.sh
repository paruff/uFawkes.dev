#!/usr/bin/env bash
# scripts/test-suite-status.sh — offline tests for suite-status.sh and
# check-status-drift.sh (AC-STATUS-01, -02, -03).
set -euo pipefail

cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fails=0
check() { # check <description> <jq -e filter> <file>
  if jq -e "$2" "$3" > /dev/null; then echo "  ok   $1"; else
    echo "  FAIL $1"
    fails=$((fails + 1))
  fi
}

# Offline stubs. gh answers the few API calls the status script makes; curl answers
# only the made-up *.example hosts and passes everything else (file://) to the real one.
mkdir -p "$TMP/bin"
REAL_CURL="$(command -v curl)"
cat > "$TMP/bin/gh" << 'STUB'
#!/usr/bin/env bash
case "$*" in
  *trees/main*) echo "index.md" ;;
  *pulls/101*) echo '{"state":"closed","at":"2026-09-30T10:00:00Z"}' ;; # merged 2 days ago
  *pulls/102*) echo '{"state":"closed","at":"2026-08-01T10:00:00Z"}' ;; # merged 62 days ago
  *pulls/103*) echo '{"state":"open","at":null}' ;;                    # not merged
  *pulls/404*) echo "gh: Not Found (HTTP 404)" >&2; exit 1 ;;
  *paruff/uFawkesAI/releases*) echo "v2.2.0" ;;
  *paruff/uFawkesObs/releases*) echo "v1.0.1" ;;
  *issues/comments/777*) echo '{"state":null,"at":"2026-09-27T10:00:00Z"}' ;; # comment posted 4 days ago
  *issues/55*) echo '{"state":"open","at":null}' ;;                           # its issue is still open
  *) echo "gh stub: unexpected call: $*" >&2; exit 1 ;;
esac
STUB
cat > "$TMP/bin/curl" << STUB
#!/usr/bin/env bash
for a in "\$@"; do url="\$a"; done
case "\$url" in
  https://ok.example*) printf 200 ;;
  https://dead.example*) printf 404 ;;
  *) exec "$REAL_CURL" "\$@" ;;
esac
STUB
chmod +x "$TMP/bin/gh" "$TMP/bin/curl"
export PATH="$TMP/bin:$PATH"

cat > "$TMP/acs.yml" << 'YML'
- id: AC-T-01
  release: Alpha
  title: Passing command
  check: command
  run: "true"
  evidence: ""
- id: AC-T-02
  release: Alpha
  title: Failing command
  check: command
  run: "echo boom; exit 3"
  evidence: ""
- id: AC-T-03
  release: Alpha
  title: Manual with evidence
  check: manual
  run: ""
  evidence: https://ok.example/run/1
  evidence_date: 2026-09-20
- id: AC-T-05
  release: Alpha
  title: PR evidence merged 2 days ago
  check: manual
  run: ""
  evidence: https://github.com/o/r/pull/101
- id: AC-T-06
  release: Alpha
  title: PR evidence merged 62 days ago
  check: manual
  run: ""
  evidence: https://github.com/o/r/pull/102
- id: AC-T-07
  release: Alpha
  title: PR evidence not merged
  check: manual
  run: ""
  evidence: https://github.com/o/r/pull/103
- id: AC-T-08
  release: Alpha
  title: Dead evidence link
  check: manual
  run: ""
  evidence: https://dead.example/x
  evidence_date: 2026-09-30
- id: AC-T-09
  release: Alpha
  title: Evidence link with no date
  check: manual
  run: ""
  evidence: https://ok.example/nodate
- id: AC-T-12
  release: Alpha
  title: Evidence older than 30 days
  check: manual
  run: ""
  evidence: https://ok.example/old
  evidence_date: 2026-08-01
- id: AC-T-13
  release: Alpha
  title: PR evidence that cannot be looked up
  check: manual
  run: ""
  evidence: https://github.com/o/r/pull/404
- id: AC-T-14
  release: Alpha
  title: Issue-comment evidence on a still-open issue
  check: manual
  run: ""
  evidence: https://github.com/o/r/issues/55#issuecomment-777
- id: AC-T-04
  release: AI 2.0
  title: Manual without evidence
  check: manual
  run: ""
  evidence: ""
YML

# Open issues in the suite repos; none by default so no test reaches the API.
echo '[]' > "$TMP/open-none.json"
export STATUS_OPEN_ISSUES_FILE="$TMP/open-none.json"

# AC-STATUS-02: output matches the R3 shape. Fixture releases are "Alpha" and "AI 2.0".
STATUS_ACS="$TMP/acs.yml" STATUS_ITEMS_FILE=scripts/testdata/suite-status-items.json \
  STATUS_OUT="$TMP/out.json" STATUS_NOW=2026-10-02T06:00:00Z bash scripts/suite-status.sh > /dev/null
echo "R3 shape:"
check "top-level keys" 'keys == ["burnup","generated_at","hygiene","next_release","releases","run_url","stale_days"]' "$TMP/out.json"
check "stale limit is 30 days" '.stale_days == 30' "$TMP/out.json"
check "ac result carries freshness" '.releases[0].ac_results | all(has("verified_at","age_days"))' "$TMP/out.json"
check "release keys" '.releases | all(has("name","order","acs","issues","blockers","routing","pace","ac_results"))' "$TMP/out.json"

# AC-STATUS-03: a failing AC is a result, not a script error.
echo "Results:"
check "failing AC recorded as fail with output" '.releases[0].ac_results | map(select(.id=="AC-T-02"))[0] | .status=="fail" and (.detail|test("boom"))' "$TMP/out.json"
# Evidence is verified, not merely present (tier 1): status, and the age that decided it.
echo "Evidence:"
ev() { jq -e --arg id "$1" --arg st "$2" --arg d "$3" \
  '.releases[0].ac_results | map(select(.id==$id))[0] | .status==$st and (.detail|test($d))' "$TMP/out.json" > /dev/null; }
evcheck() { if ev "$1" "$2" "$3"; then echo "  ok   $4"; else
  echo "  FAIL $4"
  fails=$((fails + 1))
fi; }
evcheck AC-T-03 pass "12 days old" "link that resolves + recent date passes"
evcheck AC-T-05 pass "1 day old" "PR merged yesterday passes (singular unit)"
evcheck AC-T-06 stale "61 days old" "PR merged 61 days ago is stale"
evcheck AC-T-07 manual "still open" "an open PR is not evidence yet"
evcheck AC-T-08 stale "unreachable" "a dead link is stale"
evcheck AC-T-09 stale "no evidence_date" "a link with no date is stale"
evcheck AC-T-12 stale "62 days old" "a dated link older than 30 days is stale"
evcheck AC-T-13 stale "could not verify" "evidence that cannot be looked up is stale, never pass"
evcheck AC-T-14 pass "4 days old" "an issue comment is dated by the comment, not the issue"
check "counts: 4 pass (1 command + 3 evidence), 5 stale, 1 awaiting, 1 fail" '.releases[0].acs | .pass==4 and .stale==5 and .manual_pending==1 and .fail==1' "$TMP/out.json"

# A shipped release (every goal: issue closed) keeps its evidence: it is not aged.
cat > "$TMP/acs-shipped.yml" << 'YML'
- id: AC-S-01
  release: Shipped
  title: Old evidence, release shipped
  check: manual
  run: ""
  evidence: https://github.com/o/r/pull/102
- id: AC-S-02
  release: Open
  title: Old evidence, release still open
  check: manual
  run: ""
  evidence: https://github.com/o/r/pull/102
- id: AC-S-03
  release: Shipped
  title: Dead link, release shipped
  check: manual
  run: ""
  evidence: https://dead.example/y
  evidence_date: 2026-09-30
YML
cat > "$TMP/items-shipped.json" << 'JSON'
[
  {"release":"Shipped","status":"Done","number":1,"title":"goal: release S","state":"CLOSED","url":"u/1","repo":"a","createdAt":"2026-08-01T00:00:00Z","closedAt":"2026-08-02T00:00:00Z","assigned":false,"labels":["goal"],"merged_prs":[]},
  {"release":"Open","status":"Done","number":2,"title":"goal: release O, part 1","state":"CLOSED","url":"u/2","repo":"a","createdAt":"2026-08-01T00:00:00Z","closedAt":"2026-08-02T00:00:00Z","assigned":false,"labels":["goal"],"merged_prs":[]},
  {"release":"Open","status":"Blocked","number":3,"title":"goal: release O, part 2","state":"OPEN","url":"u/3","repo":"a","createdAt":"2026-08-01T00:00:00Z","closedAt":null,"assigned":false,"labels":["goal"],"merged_prs":[]}
]
JSON
STATUS_ACS="$TMP/acs-shipped.yml" STATUS_ITEMS_FILE="$TMP/items-shipped.json" \
  STATUS_OUT="$TMP/out-shipped.json" STATUS_NOW=2026-10-02T06:00:00Z bash scripts/suite-status.sh > /dev/null
check "old evidence passes once every goal of its release is closed" '[.releases[].ac_results[]] | map(select(.id=="AC-S-01"))[0].status=="pass"' "$TMP/out-shipped.json"
check "one open goal keeps the release unshipped, so old evidence is stale" '[.releases[].ac_results[]] | map(select(.id=="AC-S-02"))[0].status=="stale"' "$TMP/out-shipped.json"
check "a dead link stays stale even after the release ships" '[.releases[].ac_results[]] | map(select(.id=="AC-S-03"))[0].status=="stale"' "$TMP/out-shipped.json"
check "manual without evidence is pending" '.releases[1].ac_results[0].status=="manual"' "$TMP/out.json"
check "next release is the first not fully passing" '.next_release=="Alpha"' "$TMP/out.json"

# Project data: use the fixture with matching release names.
cat > "$TMP/acs2.yml" << 'YML'
- id: AC-T-10
  release: AI 2.0
  title: Command
  check: command
  run: "true"
  evidence: ""
- id: AC-T-11
  release: Dojo 0.2
  title: Manual
  check: manual
  run: ""
  evidence: ""
YML
STATUS_ACS="$TMP/acs2.yml" STATUS_ITEMS_FILE=scripts/testdata/suite-status-items.json \
  STATUS_OUT="$TMP/out2.json" STATUS_NOW=2026-10-02T06:00:00Z bash scripts/suite-status.sh > /dev/null
echo "Project data:"
check "issue counts" '.releases[0].issues == {"done":3,"in_progress":1,"todo":1,"total":5}' "$TMP/out2.json"
check "blocker listed" '.releases[0].blockers | length == 1 and .[0].number == 111' "$TMP/out2.json"
check "routing split" '.releases[0].routing == {"goal":2,"nemotron":2,"flash":1}' "$TMP/out2.json"
check "pace: 3 closed in 28d, 2 open -> 2/(3/4) = 2.7 weeks" '.releases[0].pace == {"closed_last_28d":3,"weeks_to_done_estimate":2.7}' "$TMP/out2.json"
check "an open issue with a merged PR is listed as likely done" '.releases[0].likely_done | length == 1 and .[0].prs[0].number == 501' "$TMP/out2.json"
check "issues with no merged PR are not" '.releases[1].likely_done == []' "$TMP/out2.json"
check "a release umbrella (goal: title) with merged PRs is not; the release closes it" '[.releases[0].likely_done[].prs[].number] | index(502) | not' "$TMP/out2.json"
check "likely done still counts as open, not done" '.releases[0].issues.done == 3' "$TMP/out2.json"
check "pace hidden with too little data" '.releases[1].pace.weeks_to_done_estimate == null' "$TMP/out2.json"
check "ready list only on next release (Dojo 0.2 here)" '(.releases[1].ready | length) == 1 and (.releases[0] | has("ready") | not)' "$TMP/out2.json"
check "burn-up ends at now with totals" '.burnup[-1] == {"date":"2026-10-02","done":3,"total":6}' "$TMP/out2.json"

# Board drift: the board says Done but GitHub says open (and the reverse), and
# open blocker/security issues the board has never seen.
echo "Board drift:"
cat > "$TMP/drift-items.json" << 'JSON'
[
  {"release":"R","status":"Done","number":1,"title":"done but open","state":"OPEN","url":"u/1","repo":"a","createdAt":"2026-09-01T00:00:00Z","closedAt":null,"assigned":false,"labels":[],"merged_prs":[]},
  {"release":"R","status":"In Progress","number":2,"title":"closed not done","state":"CLOSED","url":"u/2","repo":"a","createdAt":"2026-09-01T00:00:00Z","closedAt":"2026-09-20T00:00:00Z","assigned":false,"labels":[],"merged_prs":[]},
  {"release":"R","status":"Done","number":3,"title":"in sync","state":"CLOSED","url":"u/3","repo":"a","createdAt":"2026-09-01T00:00:00Z","closedAt":"2026-09-20T00:00:00Z","assigned":false,"labels":[],"merged_prs":[]},
  {"release":"R","status":"Todo","number":4,"title":"open and honest","state":"OPEN","url":"u/4","repo":"a","createdAt":"2026-09-01T00:00:00Z","closedAt":null,"assigned":false,"labels":["security"],"merged_prs":[]}
]
JSON
cat > "$TMP/drift-open.json" << 'JSON'
[
  {"repo":"a","number":1,"title":"done but open","url":"u/1","labels":[]},
  {"repo":"a","number":4,"title":"open and honest","url":"u/4","labels":["security"]},
  {"repo":"a","number":5,"title":"blocker nobody added","url":"u/5","labels":["release-blocker"]},
  {"repo":"b","number":4,"title":"same number, other repo, security","url":"u/b4","labels":["type-security"]},
  {"repo":"b","number":6,"title":"plain issue off the board","url":"u/6","labels":["bug"]}
]
JSON
STATUS_ACS="$TMP/acs2.yml" STATUS_ITEMS_FILE="$TMP/drift-items.json" STATUS_OPEN_ISSUES_FILE="$TMP/drift-open.json" \
  STATUS_OUT="$TMP/out-drift.json" STATUS_NOW=2026-10-02T06:00:00Z bash scripts/suite-status.sh > "$TMP/drift.log"
check "an open issue the board calls Done is flagged" '.hygiene.done_but_open | map(.number) == [1]' "$TMP/out-drift.json"
check "a closed issue the board doesn't call Done is flagged" '.hygiene.closed_not_done | map(.number) == [2]' "$TMP/out-drift.json"
check "off-board blocker/security issues are flagged, matched on repo and number" '.hygiene.off_board | map("\(.repo)#\(.number)") == ["a#5","b#4"]' "$TMP/out-drift.json"
check "an unlabelled off-board issue is not" '.hygiene.off_board | map(.number) | index(6) | not' "$TMP/out-drift.json"
if grep -q '^::warning title=Board drift::Done on the board but still open: a#1$' "$TMP/drift.log"; then
  echo "  ok   drift prints an Actions warning"
else
  echo "  FAIL drift should print an Actions warning"
  fails=$((fails + 1))
fi
check "no drift, no flags" '.hygiene == {"done_but_open":[],"closed_not_done":[],"off_board":[]}' "$TMP/out.json"

# AC-STATUS-03: a broken script (bad YAML) exits non-zero.
echo "Script errors:"
printf 'not: [a list' > "$TMP/bad.yml"
if STATUS_ACS="$TMP/bad.yml" STATUS_ITEMS_FILE=scripts/testdata/suite-status-items.json \
  STATUS_OUT="$TMP/bad.json" bash scripts/suite-status.sh > /dev/null 2>&1; then
  echo "  FAIL bad YAML should exit non-zero"
  fails=$((fails + 1))
else
  echo "  ok   bad YAML exits non-zero"
fi

# The machine-checked criteria (scripts/checks/). Each runs against a fixture here.
echo "Checks:"
ok() { echo "  ok   $1"; }
bad() {
  echo "  FAIL $1"
  fails=$((fails + 1))
}
# board checks read the items file suite-status.sh already fetched
cat > "$TMP/items-bad.json" << 'JSON'
[{"repo":"R","number":1,"title":"routed","state":"OPEN","release":"Obs 1.0","labels":["goal"]},
 {"repo":"R","number":2,"title":"unrouted","state":"OPEN","release":"Obs 1.0","labels":["bug"]},
 {"repo":"R","number":3,"title":"double","state":"OPEN","release":"Obs 1.0","labels":["goal","model:mimo-v2.6-flash"]},
 {"repo":"R","number":4,"title":"closed unrouted","state":"CLOSED","release":"Obs 1.0","labels":[]},
 {"repo":"R","number":5,"title":"a blocker","state":"OPEN","release":"Obs 1.0","labels":["goal","release-blocker"]}]
JSON
cat > "$TMP/items-ok.json" << 'JSON'
[{"repo":"R","number":1,"title":"routed","state":"OPEN","release":"Obs 1.0","labels":["goal"]},
 {"repo":"R","number":4,"title":"closed unrouted","state":"CLOSED","release":"Obs 1.0","labels":[]},
 {"repo":"R","number":6,"title":"blocker in another release","state":"OPEN","release":"AI 2.0","labels":["goal","release-blocker"]}]
JSON
out="$(STATUS_ITEMS_JSON="$TMP/items-bad.json" bash scripts/checks/ac-suite-02.sh 2>&1)" && bad "AC-SUITE-02 should fail on unrouted and double-routed issues" \
  || { grep -q "R#2" <<< "$out" && grep -q "R#3" <<< "$out" && ! grep -q "R#4" <<< "$out" && ok "AC-SUITE-02 names unrouted and double-routed open issues, ignores closed"; }
STATUS_ITEMS_JSON="$TMP/items-ok.json" bash scripts/checks/ac-suite-02.sh > /dev/null && ok "AC-SUITE-02 passes when every open issue has one routing label" || bad "AC-SUITE-02 should pass"
out="$(STATUS_ITEMS_JSON="$TMP/items-bad.json" bash scripts/checks/ac-obs-02.sh 2>&1)" && bad "AC-OBS-02 should fail with an open blocker" \
  || { grep -q "R#5" <<< "$out" && ok "AC-OBS-02 names the open Obs 1.0 blocker"; }
STATUS_ITEMS_JSON="$TMP/items-ok.json" bash scripts/checks/ac-obs-02.sh > /dev/null && ok "AC-OBS-02 ignores blockers in other releases" || bad "AC-OBS-02 should pass"

# checks that read GitHub, pointed at a file:// tree
RAW="$TMP/raw"
for r in uFawkes.dev uFawkesAI uFawkesObs uFawkesPipe uFawkesDevX uFawkesDojo fawkes; do
  mkdir -p "$RAW/$r/main/.github/workflows"
  printf '# %s\nA stack. Replaced Jenkins with Woodpecker.\n' "$r" > "$RAW/$r/main/README.md"
  printf '# intent\n' > "$RAW/$r/main/INTENT.md"
  : > "$RAW/$r/main/.github/workflows/artifact-chain.yml"
  : > "$RAW/$r/main/.artifact-chain-paths"
done
printf '# site\n' > "$RAW/uFawkes.dev/main/index.md"
export CHECK_RAW_BASE="file://$RAW"
bash scripts/checks/ac-suite-03.sh > /dev/null && ok "AC-SUITE-03 passes when every repo has the three files" || bad "AC-SUITE-03 should pass"
rm "$RAW/uFawkesObs/main/.artifact-chain-paths"
out="$(bash scripts/checks/ac-suite-03.sh 2>&1)" && bad "AC-SUITE-03 should fail on a missing file" \
  || { grep -q "uFawkesObs: missing .artifact-chain-paths" <<< "$out" && ok "AC-SUITE-03 names the repo and the missing file"; }
bash scripts/checks/ac-suite-01.sh > /dev/null && ok "AC-SUITE-01 passes when every retired mention is explained" || bad "AC-SUITE-01 should pass"
printf '# fawkes\nJenkins runs our CI/CD pipelines.\n' > "$RAW/fawkes/main/README.md"
out="$(bash scripts/checks/ac-suite-01.sh 2>&1)" && bad "AC-SUITE-01 should fail on an unexplained Jenkins claim" \
  || { grep -q "fawkes:README.md:2" <<< "$out" && ok "AC-SUITE-01 names the file and line of the unexplained claim"; }
printf '# Pipe\n| uFawkesRes* |\n' > "$RAW/uFawkesPipe/main/README.md"
printf '# fawkes\nfine\n' > "$RAW/fawkes/main/README.md"
bash scripts/checks/ac-suite-01.sh > /dev/null && ok "AC-SUITE-01 honours the reviewed allowlist" || bad "AC-SUITE-01 should honour the allowlist"
for r in uFawkes.dev uFawkesAI uFawkesObs uFawkesPipe uFawkesDevX uFawkesDojo fawkes; do
  mkdir -p "$RAW/$r/main/.devcontainer"
  printf '{"image": "ghcr.io/paruff/fawkes-space:2.2.0@sha256:abc"}\n' > "$RAW/$r/main/.devcontainer/devcontainer.json"
done
bash scripts/checks/ac-ai-05.sh > /dev/null && ok "AC-AI-05 accepts a version tag plus digest" || bad "AC-AI-05 should accept :2.2.0@sha256:"
printf '{"image": "ghcr.io/paruff/fawkes-space:2.2.0"}\n' > "$RAW/fawkes/main/.devcontainer/devcontainer.json"
out="$(bash scripts/checks/ac-ai-05.sh 2>&1)" && bad "AC-AI-05 should fail on a bare version tag" \
  || { grep -q "fawkes: does not pin" <<< "$out" && ok "AC-AI-05 rejects a version tag with no digest" || bad "AC-AI-05 failed for the wrong reason: $out"; }
printf '| [uFawkesAI](/ai/) | [v2.2.0](https://github.com/paruff/uFawkesAI/releases/tag/v2.2.0) | Released |\n| [uFawkesObs](/obs/) | [v1.0.1](https://github.com/paruff/uFawkesObs/releases/tag/v1.0.1) | Released | [evidence](https://github.com/paruff/uFawkesObs/releases/tag/v1.0.0) |\n' > "$TMP/compat.md"
COMPAT_FILE="$TMP/compat.md" bash scripts/checks/ac-site-01.sh > /dev/null && ok "AC-SITE-01 passes when every matrix row is the newest release, ignoring links in other columns" || bad "AC-SITE-01 should pass"
printf '| [uFawkesObs](/obs/) | [v1.0.0](https://github.com/paruff/uFawkesObs/releases/tag/v1.0.0) | Released |\n' > "$TMP/compat.md"
out="$(COMPAT_FILE="$TMP/compat.md" bash scripts/checks/ac-site-01.sh 2>&1)" && bad "AC-SITE-01 should fail on a stale row" \
  || { grep -q "uFawkesObs: matrix says v1.0.0, newest release is v1.0.1" <<< "$out" && ok "AC-SITE-01 names the stale row" || bad "AC-SITE-01 failed for the wrong reason: $out"; }
unset CHECK_RAW_BASE
mkdir -p "$TMP/dojo/modules"
printf 'Module 5 uses Jenkins for CI.\nFour key metrics are tracked.\n[VIDEO PLACEHOLDER]\n' > "$TMP/dojo/modules/m5.md"
out="$(CHECK_DOJO_DIR="$TMP/dojo" bash scripts/checks/ac-dojo-01.sh 2>&1)" && bad "AC-DOJO-01 should fail on unlabeled claims" \
  || { grep -q "^3 lines to fix" <<< "$out" && ok "AC-DOJO-01 counts the unlabeled lines"; }
printf 'Module 5 used Jenkins; replaced in Dojo 0.4.\n' > "$TMP/dojo/modules/m5.md"
CHECK_DOJO_DIR="$TMP/dojo" bash scripts/checks/ac-dojo-01.sh > /dev/null && ok "AC-DOJO-01 passes when the mention is labeled" || bad "AC-DOJO-01 should pass"

# AC-STATUS-01: drift check fails on a spec AC with no entry.
echo "Drift check:"
printf '#### AC-X-01: a\n#### AC-X-02: b\n' > "$TMP/spec.md"
printf -- '- id: AC-X-01\n' > "$TMP/drift.yml"
if SPEC="$TMP/spec.md" ACS="$TMP/drift.yml" bash scripts/check-status-drift.sh > /dev/null 2>&1; then
  echo "  FAIL drift should be detected"
  fails=$((fails + 1))
else
  echo "  ok   spec AC without entry fails"
fi
bash scripts/check-status-drift.sh > /dev/null && echo "  ok   real spec and acceptance.yml are in sync"

if [[ "$fails" -ne 0 ]]; then
  echo "test-suite-status: $fails FAILED"
  exit 1
fi
echo "test-suite-status: all checks passed ✅"
