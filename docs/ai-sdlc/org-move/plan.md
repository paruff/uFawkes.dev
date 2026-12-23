# Plan: finish the move to the uFawkes org, then release

**Status:** Draft for review | **Facts read:** 2026-12-23 |
**Builds on:** [suite release plan](../suite-release/plan.md), and fawkes'
`docs/ai-sdlc/ufawkes-repo-move/plan.md` and
`docs/ai-sdlc/project-board-to-org/plan.md`

The suite repos moved from `paruff` to `uFawkes` on 2026-12-22. GitHub
redirects git, web and API requests from the old names. It does not redirect
reusable workflow calls, Pages URLs or container packages, and those are what
broke. This plan repairs CI, ships the releases that are waiting, then leaves
fawkes as the only focus.

## What the move broke

| #   | Problem                                                                                                                              | Where                                                                                                                                                                                             | Evidence                                                                      |
| --- | ------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| 1   | Workflows that call `paruff/uFawkesPipe/...` don't start: "workflow was not found"                                                   | uFawkesAI, uFawkesDevX, uFawkesDojo, uFawkesObs, uFawkesPipe. uFawkes.dev and nodejs-fawkes-path make the same calls, so expect the same on their next run. fawkes is fixed (uFawkes/fawkes#3484) | uFawkesDevX run 51244571687, uFawkesDojo run 51041157769                      |
| 2   | uFawkesPipe's `shift-left-parity` check only recognises `paruff/ufawkespipe`, so fixing #1 alone fails the required Pre-flight check | `scripts/shift-left/check-shift-left-parity.sh` in uFawkesPipe                                                                                                                                    | Tried on a scratch copy of uFawkesDojo: passes before the rename, fails after |
| 3   | An org repo's `GITHUB_TOKEN` can't push to `ghcr.io/paruff/*`                                                                        | fawkes had this and works around it with a personal token. uFawkesAI (`fawkes-space`) and uFawkesPipe (`ufawkes-ci`) publish there too and haven't published since the move                       | fawkes run 51119035762                                                        |
| 4   | Signature checks expect a certificate from `github.com/paruff/...`; images signed after the move carry the new owner                 | uFawkesAI, uFawkesPipe (two reusable workflow defaults, `build-ci-image.yml`, README)                                                                                                             | fawkes needed the same fix (uFawkes/fawkes#3520)                              |
| 5   | `gitleaks-action` needs a paid licence in an org, so Secret Scan fails                                                               | uFawkesAI                                                                                                                                                                                         | run 51041480066                                                               |
| 6   | The Dojo link in this site's navigation is a 404. The Dojo is now at `https://dojo.ufawkes.dev/`                                     | uFawkes.dev, uFawkesDojo                                                                                                                                                                          | `paruff.github.io/uFawkesDojo/` returns 404                                   |

Not caused by the move, but in the way of releasing:

- uFawkesPipe's `RELEASE_PLEASE_TOKEN` has returned "Bad credentials" since
  2026-12-15.
- uFawkesPipe's `ufawkes-ci` image build has failed since 2026-12-07. The
  Trivy gate step is the likely cause; confirm before fixing.
- uFawkesAI, uFawkesDevX, uFawkesDojo, uFawkesObs and uFawkes.dev have no
  `RELEASE_PLEASE_TOKEN`. Their release PRs are opened with `GITHUB_TOKEN`,
  which doesn't trigger the required checks, so they sit blocked.
- fawkes' `DORA Metrics CI/CD` can't open its GitOps PR: "GitHub Actions is
  not permitted to create or approve pull requests".

## Phase 0: owner only

1. **Revoke a possibly exposed token.** uFawkesAI has an Actions secret whose
   _name_ has the shape of a GitHub token (`GHP_` plus 36 characters, added
   2026-11-23), so a token was probably pasted into the name field. Names
   aren't masked. Revoke that token in GitHub settings, then delete the secret.
2. **Create one release token** with Contents, Pull requests and Issues write
   on the suite repos. Store it as `RELEASE_PLEASE_TOKEN` in the five repos
   above and replace the one in uFawkesPipe. fawkes' own token works. The
   GitHub App in uFawkes/fawkes#3380 replaces it later.
3. **Allow Actions to create pull requests** in the org's Actions settings, and
   check it in uFawkesPipe, where it is off.
4. **Require two-factor authentication** for the org. It is off.
5. Never create a repo under `paruff` with an old suite name: it would end the
   redirects.

## Phase 1: repair CI

Order matters because of problem 2.

| Step | Repo                                                             | Change                                                                                                                                              |
| ---- | ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1    | uFawkesPipe                                                      | Accept both owners in the parity check, `suite_bump`'s pattern and the signature identities. Point its own `uses:` lines at `uFawkes/`. Tests first |
| 2    | uFawkesPipe                                                      | Fix the `ufawkes-ci` image build                                                                                                                    |
| 3    | uFawkesPipe                                                      | Release `v3.1.2` (updates uFawkes/uFawkesPipe#355)                                                                                                  |
| 4    | The five other product repos and nodejs-fawkes-path, in parallel | One PR each: `uses:` to `uFawkes/uFawkesPipe` at `v3.1.2`, and the pre-commit hook `rev` to `v3.1.2` in the same PR                                 |
| 5    | uFawkesAI                                                        | In its step 4 PR, run the gitleaks CLI in place of the action, as uFawkesPipe's reusable already does                                               |
| 6    | All                                                              | Rebase the open Dependabot PRs and merge those that pass. Close the uFawkesPipe bumps that step 4 replaces                                          |

Step 4 is safe to run in parallel: each PR runs its own corrected workflows.

**Images stay at `ghcr.io/paruff/*` for now.** Every repo pins them by digest
and fawkes' admission policy matches that path. Moving them during the Beta
push would put fawkes at risk for no user benefit. uFawkesAI and uFawkesPipe
take the push token fawkes uses (`GHCR_PUSH_2PARUFF_TOKEN`). Move the packages
to `ghcr.io/ufawkes` after Beta.

## Phase 2: release versions

Merge each release PR once Phase 1 is green in that repo.

| Repo        | Newest release | Next     | Release PR | Commits waiting |
| ----------- | -------------- | -------- | ---------- | --------------- |
| uFawkesPipe | v3.1.1         | v3.1.2   | #355       | 12              |
| uFawkesAI   | v3.2.0         | v3.3.0   | #386       | 46              |
| uFawkesObs  | v1.1.0         | v1.2.0   | #762       | 49              |
| uFawkesDevX | v1.4.0         | v1.4.1   | #180       | 18              |
| uFawkesDojo | 0.2.0          | v0.2.1   | #103       | 51              |
| uFawkes.dev | v1.2.0         | v1.3.0   | #193       | 76              |
| fawkes      | v0.3.172       | v0.3.173 | #3511      | 26              |

- fawkes doesn't wait for Phase 1. Its CI already works and #3511 needs only
  its checks and a review.
- uFawkesDojo's tags change from `0.2.0` to `v0.2.1`. Check that anything
  pinning its tags expects the `v`.
- uFawkes.dev goes last, with the compatibility matrix brought up to date. The
  matrix is wrong today for uFawkesPipe (says v2.0.1) and fawkes (v0.3.163).

## Phase 3: names and the board

1. **This site:** the Dojo link first, then repo links in the stack pages,
   navigation, README and `/status/`.
2. **The board:** copying Project 7 into the org is ready but not run. Run
   fawkes' `scripts/board-migrate.sh apply`, then `verify`. It only writes to
   the new board.
3. **After the board switches:** `AGENTS.md`, `CLAUDE.md`, `INTENT.md` and
   `REVIEW.md` in each repo, and `scripts/suite-status.sh` here. That script
   queries a _user_ project, so it needs an organization query as well as a new
   owner, and `SUITE_STATUS_TOKEN` needs org project access.
4. **Everything else** (docs, lab text) changes when a file is next edited.
   Redirects cover it. Leave changelogs, archives and shipped plans alone.

## Phase 4: fawkes

Beta target: **2027-01-08**. The evidence tracker marks 0 of 7 criteria Passed,
but it lags the issues:

| Milestone | Criterion                         | Where it really is                                                              | What's left                                                                                                                  |
| --------- | --------------------------------- | ------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| 0.4       | AC-BETA-02 golden paths           | Python, Java and JavaScript pass nightly on AKS, most recently 2026-12-23       | Owner accepts the JavaScript evidence                                                                                        |
| 0.4       | AC-BETA-04 sign-in                | Second-user evidence for Argo CD and Grafana posted 2026-12-22 (#3052)          | Owner accepts it; Backstage sign-in (#2629, #3463)                                                                           |
| 0.4       | AC-BETA-06 security               | Unsigned images are rejected on AKS                                             | Leave kaniko (#3220, in progress); image bumps #3117 to #3126; findings that are neither fixed nor accepted in `SECURITY.md` |
| 0.5       | AC-BETA-01 self-serve             | Not proven                                                                      | Backstage over HTTPS, then a non-maintainer's run (#2355)                                                                    |
| 0.5       | AC-BETA-05 DORA                   | Rules are live                                                                  | Per-service view and a linked screenshot                                                                                     |
| 0.6       | AC-BETA-03 install from a release | Run 11 left 16 of 32 apps unhealthy, all explained. Eight are fixed in v0.3.172 | OpenBao bootstrap in the workflow and runbook; a green run (#2353)                                                           |
| 0.6       | AC-BETA-07 docs match             | Not started                                                                     | Last, after the other six                                                                                                    |

**Decided 2026-12-23: 0.4 ships alone, as `v0.4.0`.** It is the closest
milestone, its epic was split out so it could ship alone (#3228), and it gives
a public release before the harder 0.5 and 0.6 proofs. All of Beta by
2027-01-08 is unlikely: 0.5 needs another person's time and 0.6 has not had a
green run in 11 attempts.

Order:

1. Merge #3511.
2. Close 0.4: owner decisions, then #3220, #2629 with #3463, and the image
   bumps. Tag with `Release-As: 0.4.0`; release-please is set to patch bumps
   and won't reach 0.4.0 by itself.
3. Alongside, retry AC-BETA-03 on the newest tag once the OpenBao step exists.
4. Book the non-maintainer for the 0.5 run now. `auker315` already signs in as
   a developer; `deilert00` was the earlier choice, not confirmed.

GitHub shows `v0.3.69` as fawkes' "Latest" release because newer ones are
pre-releases. Decide whether `v0.4.0` should take that label.

## Do the PRD, roadmap and milestones agree?

On scope, yes. fawkes' PRD (`docs/prd/active.md`), its release roadmap
(`docs/ai-sdlc/release-roadmap/plan.md`) and the GitHub milestones all give 0.4
the same three criteria, AC-BETA-02, 04 and 06, and let it ship on its own.
Self-serve proof (AC-BETA-01) belongs to 0.5 in all three.

The documents around them have drifted:

| #   | Mismatch                                                                                                                                                                                            | Fix                                                                                                                                                  | Repo        |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| 1   | The security bar has two versions. The roadmap and the 0.4 milestone say no high or critical finding; the spec says no fixable one. Neither matches the decision that accepted findings don't block | Use one sentence in the spec, roadmap, epic #3228 and milestone: no high or critical finding that isn't accepted in `SECURITY.md` with a review date | fawkes      |
| 2   | The suite plan and the compatibility page say Alpha is still ahead and will be `v0.4.0`. fawkes says Alpha shipped on 2026-12-08, and 0.4 is now "Golden paths you can trust"                       | Record Alpha as shipped, with its evidence, and point Phase 7 at fawkes' release roadmap                                                             | uFawkes.dev |
| 3   | `/fawkes/` says pre-alpha, `v0.3.95`, and offers a notice "when Alpha ships"                                                                                                                        | Say Alpha, and link the matrix for the version                                                                                                       | uFawkes.dev |
| 4   | fawkes' README says Alpha at the top and "v0.3.165, pre-alpha" further down                                                                                                                         | Say Alpha in both places and link to Releases, not a version                                                                                         | fawkes      |
| 5   | `ROADMAP.md` is the June suite roadmap. A banner says its phases are out of date                                                                                                                    | Archive it, and point links at the release roadmap                                                                                                   | fawkes      |
| 6   | AC-BETA-07 requires `MILESTONES.md` to describe Beta, but that file is archived and says not to update it                                                                                           | Name the release roadmap in AC-BETA-07 instead                                                                                                       | fawkes      |
| 7   | The PRD lists uFawkesSec as a separate stack; it was merged into uFawkesPipe                                                                                                                        | Remove it                                                                                                                                            | fawkes      |
| 8   | The evidence tracker shows nothing posted for sign-in or signed images, though both have evidence on their issues                                                                                   | Link the evidence                                                                                                                                    | fawkes      |
| 9   | The 0.4 milestone holds 29 open issues, more than its three criteria need                                                                                                                           | Move what no criterion needs to a later milestone, so the milestone shows what blocks the release                                                    | fawkes      |

Fix 1, 8 and 9 before `v0.4.0`: they define when it is done. Fix 2, 3 and 4 with
the release, since they are public claims.

## Decisions for the owner

Decided on 2026-12-23:

- 0.4 ships alone, as `v0.4.0`. Self-serve proof stays in 0.5.
- Findings accepted in `SECURITY.md` don't block AC-BETA-06. The spec changes to
  say so (row 1 above).

Still open:

| #   | Question                                           | Recommendation                                                                                   |
| --- | -------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| 1   | Accept the JavaScript nightly runs for AC-BETA-02? | Yes                                                                                              |
| 2   | What counts as a healthy install for AC-BETA-03?   | Bootstrap generated secrets in the workflow, and list by name the apps that need a human's token |
| 3   | Move images to `ghcr.io/ufawkes` now?              | After Beta                                                                                       |

## Verification Strategy

- **Phase 1:** in each repo, a PR's required checks start and pass, and
  `git grep -iE 'uses: *paruff/ufawkespipe' -- .github` finds nothing. Parity
  has a test for each owner. One image publish each from uFawkesAI and
  uFawkesPipe succeeds, and `cosign verify` passes with the new identity.
- **Phase 2:** `gh release list` shows each new version, and AC-SITE-01 is green
  on `/status/`.
- **Phase 3:** no 404 among this site's links, `board-migrate.sh verify` reports
  no differences, and the next daily status build reads the org board.
- **Phase 4:** each criterion links a run, a sync or a screenshot in fawkes'
  evidence tracker. A merged PR is not evidence.

## Rollback

Workflow changes revert with `git revert`. Release tags are never moved or
deleted; a bad release gets a new patch. The old board stays untouched until
cutover.
