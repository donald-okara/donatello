# Eval results, 2026-12-05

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
