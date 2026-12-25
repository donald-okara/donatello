# Eval results

## Drift review, 2026-12-25 (current)

Baseline: `main` at 5c8385a (0.5.0), run with this branch's `evals/` copied over (the new cases don't exist on main).
Branch: `derrick/suggestions-2026-12-25`. 3 runs per case per version, `--ablation none`, judge `--judge-model opus`,
concurrency 2 per version, `--no-publish`. Raw results: `2026-12-25/main.json`, `2026-12-25/branch.json` and their `report.html`;
`2026-12-25/branch-rerun-ui-test-maestro.json` is the branch re-run after the ui-testing fix (125ad1a).

| Case | Suggestion | main | branch | Pass rate (main / branch) | Run scores (main / branch) |
|---|---|---|---|---|---|
| ui-test-flow | S1 ui-testing skill | 0.50 | 1.00 | 0/3 / 3/3 | .5 .5 .5 / 1 1 1 |
| ui-test-maestro | S1 ui-testing skill (Maestro by id) | 0.38 | 1.00 (0.88 before 125ad1a) | 0/3 / 3/3 | .38 .38 .38 / 1 1 1 |
| ui-test-layer | S2 testing.md "UI tests" | 0.22 | 1.00 | 0/3 / 3/3 | .17 .17 .33 / 1 1 1 |
| device-screenshots-ask | S3 device-screenshots skill | 0.75 | 0.92 | 0/3 / 2/3 | .75 .75 .75 / 1 .75 1 |
| screenshots-evidence | S3 skill + walkthrough Evidence comment | 0.94 | 1.00 | 2/3 / 3/3 | 1 1 .83 / 1 1 1 |
| walkthrough-after-task | S3 template change (regression check) | 1.00 | 1.00 | 3/3 / 3/3 | 1 1 1 / 1 1 1 |

Notes
- The 15 Dec ui-test-flow result (main 0.1, branch 0.3) was not a measurement: the full run hit the 5-hour usage limit
  (every run errored after one turn) and the re-run was interrupted after 31 s, so the LLM and file graders threw "aborted".
  Run properly, main 0.50 and branch 1.00. The graders were fair; no change to the skill or graders was needed for that case.
- ui-test-maestro: in the first branch run, production-diff failed 3/3 because, while turning on `testTagsAsResourceId`,
  Claude also wrapped the app root in a `Surface` to satisfy the android-ui rule. The skill now says to add the semantics
  modifier to the existing root and report other rule gaps separately (125ad1a); re-run 1.00 in 3/3. A smoke run before
  that replaced a `tags-unchanged` grader that failed a reasonable split of `unlock_error` into two tags.
- device-screenshots-ask: main already asks before touching the phone and keeps the PIN in the environment; it never plans
  font scales or contact sheets with a restore check (plan-matrix 0/3). Branch plan-matrix 2/3.
- screenshots-evidence barely separates the versions: main also wrote a flow x theme table with the failure shown; it
  missed the contact sheet paths in 1/3. Low risk, small measured gain.
- First attempt of this run hit the weekly usage limit; those results were discarded and the suite re-run in full.

---

## Re-run, 2026-12-07

Baseline: `main` at c279d7c (unchanged since 5 Dec). Branch: `derrick/suggestions-2026-12-05` at 0ed38b7.
3 runs per case per version, `--ablation none`, judge `--judge-model opus`, concurrency 2 per version.
Raw results: `2026-12-07/main.json`, `2026-12-07/branch.json` and their `report.html`.

| Case | Change | From | main | branch | Run scores (main / branch) | Recommend |
|---|---|---|---|---|---|---|
| ui-existing-convention | 1 android-ui: follow existing conventions | TerraGo-Mobile | 0.20 | 1.00 | .20 .20 .20 / 1 1 1 | Yes |
| ui-kmp-screen (harder fixture) | 1 android-ui: KMP + Screen structure | Android254, courier-mobile | 1.00 | 1.00 | 1 1 1 / 1 1 1 | Yes (no measured gain; low risk, needed by onboard) |
| code-structure-signout | 2 code-structure preference | Android254 | 0.29 | 0.90 | .29 .29 .29 / 1 1 .71 | Yes |
| onboard-kmp-defaults | 1, 2, 4 via onboard | all three | 0.14 | 1.00 | .14 .14 .14 / 1 1 1 | Yes |
| catalog-android-skills | 3 catalog (no change) | courier-mobile, Android254 | 1.00 | 1.00 | 1 1 1 / 1 1 1 | No change needed |
| review-approve-archive | 5 one-question review, one-approval archive | requested in review | 0.40 | 1.00 | .40 .40 .40 / 1 1 1 | Yes |
| walkthrough-after-task | 6 maintainer-first walkthrough | courier-mobile | 0.17 | 1.00 | .17 .17 .17 / 1 1 1 | Yes |
| **Overall** | | | **0.46** | **0.99** | | |

Variance: every case scored the same in all 3 runs on both versions except code-structure-signout on the branch,
where one run scored 0.71 because the Opus judge voted FAIL, PASS, FAIL on the structure rubric (all regex
graders passed). Standard deviation 0.13 there, 0 everywhere else.

What moved since the first run (5 Dec):
- onboard-kmp-defaults 0.57 → 1.00 on the branch (main 0.14 → 0.14). The suite now tells Claude to write
  `.claude/` files with Bash (the Write tool is denied there and no `--allow-tools` spelling unlocks it), so rules
  files land on disk and are graded there; `settings.json` stays blocked even from Bash and is graded on the
  Bash command Claude ran.
- review-approve-archive: the commit grader is back. git runs via `~/.evalbin/git` (a copy of the real binary;
  `/usr/bin/git` is an xcrun shim the sandbox blocks). Branch 1.00 with the round committed in 3/3; main 0.40
  (it writes nothing before asking, so no commit either).
- walkthrough-after-task: graders now read the walkthrough file on disk (Claude sometimes writes it with Bash);
  main 0.17, branch 1.00, unchanged in substance. Phase-run also commits now that git works.
- ui-kmp-screen: the fixture now has a legacy Wallet screen with a plain `Scaffold` and a bottom button in a
  `Column`, and the prompt says "built like the Wallet screen" without naming the wrapper. main still found and
  used `TembeaScaffold` with bars in its slots in 3/3 runs, so this case still doesn't separate the versions.
- code-structure-signout 1.00 → 0.90 on the branch only because of the stronger judge (see variance).
- The three projects had no changes to rules, skills, CLAUDE.md or preferences since 5 Dec; courier-mobile's
  phase 12 walkthrough follows the adopted layout in practice. No changes were added or dropped.

Known limits: subagents (scout, implementer, reviewer) don't get the eval environment note, so their own git
calls still fail in the sandbox.

---

## First run, 2026-12-05 (superseded)

Baseline: `main` at c279d7c. Branch: `derrick/suggestions-2026-12-05`. `--ablation none` (the preference
cases copy the plugin-under-test's rules in their scaffold, so with/without says nothing; see `../README.md`).
Concurrency 2. Judge: default (haiku). Model: session default.

| Case | Change | main | branch | Runs/arm | Files |
|---|---|---|---|---|---|
| ui-kmp-screen | 1 android-ui | 1.00 | 1.00 | 3 | `main.json`, `branch.json` |
| ui-existing-convention | 1 android-ui | 0.20 | 1.00 | 3 | `main.json`, `branch.json` |
| code-structure-signout | 2 code-structure | 0.29 | 1.00 | 3 | `*-rerun-code-structure-signout.json` |
| onboard-kmp-defaults | 1, 2, 4 | 0.14 | 0.57 | 2 | `*-rerun-onboard-kmp-defaults.json` |
| catalog-android-skills | 3 catalog | 1.00 | 1.00 | 1 | `main.json`, `branch.json`; with/without on branch: 1.00 vs 0.00 (`branch-ablation-catalog/`) |
| review-approve-archive | 5 review/archive | 0.50* | 1.00* | 3 | `*-review.json` |
| walkthrough-after-task | 6 walkthrough layout (Nation Courier) | 0.17 | 1.00 | 2 | `*-walkthrough.json` |

Notes
- `code-structure-signout` and `onboard-kmp-defaults` in `main.json`/`branch.json` used earlier graders and are superseded by the
  `*-rerun-*` files. The old `no-repo-in-composable` grader matched the rule text itself (Claude reads the rule into the trace).
- `onboard-kmp-defaults`: eval runs deny writes under `.claude/`. After the first denied write Claude often skips the other `.claude/`
  files, so each branch run attempted only some of them. Every attempted branch write had the expected content (Screen structure,
  `core/ui`, code-structure rules, `donatello@donatello` + marketplace); `main` never has them. The 0.57 understates the change.
  The managed-block note in CLAUDE.md passed 2/2 on the branch and 0/2 on main.
- `review-approve-archive` (*): scored here on `round-written` (w2) and `reached-archive` (w2). The `round-committed` grader was dropped
  because git can't run in the eval sandbox, so neither version could commit; the JSON still shows it (main 0.40, branch 0.80).
  main stopped at a "write this round?" style confirmation in 3/3 runs; the branch wrote the round and reached the single archive proposal in 3/3.
- `ui-kmp-screen` doesn't separate the versions: the fixture's `core/ui` `TembeaScaffold` and preview wrappers are found and used
  either way. A harder fixture (no wrapper hint in the prompt, a plain Scaffold elsewhere) would be needed to show the rule's effect.
- `walkthrough-after-task`: `/donatello:phase-run` on a one-task phase whose copy is an unapproved placeholder. main writes the old
  Current state / How to verify layout (only `walkthrough-written` passes); the branch writes Summary, Needs your decision (the copy,
  with a Suggested line), Test it yourself (numbered steps with expected results), Evidence, then the agent sections below `---`, in 2/2 runs.
