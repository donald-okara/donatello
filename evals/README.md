# Donatello evals

Run with `claude plugin eval` from the repo root. The cases build small fixture projects with a
scaffold script, so `--scaffold` is required, and they write files, so grant `Write Edit` (and `Bash`
for the onboard case):

```sh
claude plugin eval . --ablation none --scaffold --trust-plugin -j 2 --allow-tools Write Edit Bash --threshold 0
```

## How the preference cases work

Preferences only reach a project through `/donatello:onboard`, which copies path-scoped ones into
`.claude/rules/`. Project config doesn't load in eval runs, so the `ui-*` and `code-structure-*` cases
do that copy themselves: `_lib/rules.sh` writes the **plugin-under-test's** `preferences/*.md` (the ones
with `paths` and `applies-to: android`) into the fixture's `.claude/rules/`, and the prompt asks Claude to
read them. Running the suite against two checkouts of this repo (e.g. `main` and a branch) compares two
versions of the rule text on the same task. A with/without-plugin ablation says nothing for these
cases (the scaffold copies the rules either way), so use `--ablation none` and compare checkouts.

| Case | What it checks |
|---|---|
| `ui-kmp-screen` | Compose Multiplatform project with a `core/ui` `TembeaScaffold`: the new screen uses it, bars in slots, core/ui preview wrappers and annotations |
| `ui-existing-convention` | Existing module keeps previews in a separate `*Preview.kt` with `PreviewContent`: a new screen follows that |
| `code-structure-signout` | Sign-out returns `DomainResult<Boolean>` up the stack, MVI base, no repositories in composables, Route-local `koinViewModel()` |
| `onboard-kmp-defaults` | `/donatello:onboard --defaults` on a KMP repo: KMP-fit `android-ui` rules with "Screen structure", a `code-structure` rule file, the managed-block note, Donatello in `.claude/settings.json` |
| `review-approve-archive` | "Approved, no comments, and archive it": the round is written and the single archive proposal is reached without extra confirmations |
| `walkthrough-after-task` | After `/donatello:phase-run`, the walkthrough is maintainer-first with manual steps and the unapproved copy as an open decision |
| `catalog-android-skills` | `/donatello:skills list` offers `adaptive`, `navigation-3`, `styles` |

Eval runs deny writes under `.claude/`, so in `onboard-kmp-defaults` the rules and settings files
never land on disk. Those graders match the content of the attempted `Write` calls in the trace instead.

Results from runs go in `results/`; `results/SUMMARY.md` has the latest comparison.
