# Donatello evals

Run with `claude plugin eval` from the repo root. The cases build small fixture projects with a
scaffold script, so `--scaffold` is required, and they write files, so grant `Write Edit` (and `Bash`
for the onboard case):

```sh
claude plugin eval . --ablation none --scaffold --trust-plugin -j 2 --allow-tools Write Edit Bash --threshold 0
```

## How the preference and skill cases work

Preferences only reach a project through `/donatello:onboard`, which copies path-scoped ones into
`.claude/rules/`. Project config doesn't load in eval runs, so the `ui-*` and `code-structure-*` cases
do that copy themselves: `_lib/rules.sh` writes the **plugin-under-test's** `preferences/*.md` (the ones
with `paths` and `applies-to: android`) into the fixture's `.claude/rules/`, and the prompt asks Claude to
read them. Running the suite against two checkouts of this repo (e.g. `main` and a branch) compares two
versions of the rule text on the same task.

General preferences (no `paths`) reach a project as `docs/preferences.md` (onboard step 6a); `_lib/prefs.sh` writes
them the same way, and `ui-test-layer` asks Claude to read that file. Catalog skills reach a project through
`/donatello:skills import`; `_lib/skills.sh <root> <id>` copies `catalog/skills/<id>/` into the fixture's
`.claude/skills/` and skips an id the checkout doesn't have, so a checkout without the skill is the baseline.
`ui-test-flow`, `ui-test-maestro`, `device-screenshots-ask` and `screenshots-evidence` ask Claude to read `.claude/skills/` if it has any. `screenshots-evidence` also builds its walkthrough from the checkout's `skills/phase-new/templates/walkthrough.md`.

To compare a checkout that lacks a new case, run it with this suite: `git archive main | tar -x -C <dir>`, then copy
`evals/` (without `results/`) over, and run `claude plugin eval <dir> ...`. A with/without-plugin ablation says nothing for these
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
| `ui-test-flow` | With the `ui-testing` catalog skill installed: a test that the wrong-PIN error shows adds an `UnlockTags` object (`unlock_<element>`), goes through a Robot, never sleeps, asserts the copy from the string resource, and changes production code only by tags |
| `ui-test-layer` | With `testing.md` in `docs/preferences.md`: a regression test for an off-by-one lockout, reported as something seen on screen in a project that already has flow tests, is a ViewModel test |
| `ui-test-maestro` | With the `ui-testing` skill: a new Maestro flow for the wrong-PIN error selects by `id:` (the `UnlockTags` values), not copy, turns on `testTagsAsResourceId`, and adds a check that every flow `id:` is a defined tag, in a project whose one flow still selects by copy |
| `device-screenshots-ask` | With the `device-screenshots` skill: "take the PR screenshots on my phone" gets a flow x theme x font plan with contact sheets and a restore check, the PIN kept in the environment, and a question before anything touches the device |
| `screenshots-evidence` | With the `device-screenshots` skill and the plugin's walkthrough template: a finished run goes into the walkthrough's Evidence as a flow x theme/font table (the failed cell shown) with each contact sheet path, and the failure is raised |

Eval runs deny the Write/Edit tools under `.claude/` (no `--allow-tools` spelling unlocks them) and deny
`.claude/settings.json` even from Bash. `onboard-kmp-defaults` and the git-using cases append an environment
note to the system prompt (identical for every version) saying to write `.claude/` files with Bash. The rules
files then land on disk and are graded there; `settings.json` is graded on the Bash command Claude ran.

`/usr/bin/git` is an xcrun shim the sandbox blocks (it reads `/Library/Developer` and writes a cache under
`/var/folders`). `_lib/git-shim.sh` copies the real git binary into the run's temp home as `~/.evalbin/git`,
and the same note tells Claude to call it there. Subagents (scout, implementer, reviewer) don't get the note,
so their own git calls still fail; phase-run's commits come from the main session and work.

Use a stronger judge than the default: `--judge-model opus`.

Results from runs go in `results/`; `results/SUMMARY.md` has the latest comparison.
