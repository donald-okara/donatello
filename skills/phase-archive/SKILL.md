---
name: phase-archive
description: Close out a Donatello phase: finalize the walkthrough, promote decisions and requirements to the project docs, and move it to .spec/archive/, all behind one approval.
argument-hint: "[phase]"
disable-model-invocation: true
---

# Archive a phase

Close out a phase so that what it shipped lives on in the project docs and the phase folder moves to the archive. Arguments: `$ARGUMENTS`

Nothing is deleted. Doc paths are the ones the Donatello block in `CLAUDE.md` names (defaults: `docs/architecture.md`, `docs/requirements.md`).

**One approval.** Gather everything first, then show a single proposal and apply all of it, commit included, on one yes. Don't ask anything before the proposal. Any choice the situation needs (unticked tasks, missing or unapproved review) is part of that same proposal, with a default.

## 1. Gather (no questions)

- **Phase:** the one named in the arguments, or else the single directory in `.spec/ongoing/`. If there are several, ask which one (the only question allowed before the proposal). If there are none, say so and stop.
- **Tasks:** read `<phase>/tasks.md` and note unticked tasks.
- **Review:** read the last `## Review` heading in `<phase>/review.md`, if the file exists: approved (partial or not), changes requested, or none. When `phase-review` hands over a round it just recorded, use that.
- **Walkthrough:** read `<phase>/walkthrough.md` if it exists.

## 2. Prepare (still no questions)

**Walkthrough.** If it exists: make **Summary**, **Test it yourself** and **Evidence** cover the phase as a whole; rewrite **Current state** as a closing summary in 10 lines or fewer (what shipped, what was deferred or dropped, open issues), listing carried-over tasks by title under `Carried over:` plus any `Deferred:` items from `overview.md` (`/donatello:phase-new` reads this when planning the next phase). An older walkthrough with **How to verify** keeps that section. If it's missing, build it from `../phase-new/templates/walkthrough.md` (relative to this skill's directory, HTML comments removed): **Changes by task** from `tasks.md` and the git history since the phase started (start: `git log --format=%h --diff-filter=A -- <phase>/tasks.md`; then `git log --oneline <start>..HEAD` and `git show --stat`, not full diffs), **Evidence** from each task's Check line, **Summary** from the overview and the changes, then Current state as above.

**Open decisions.** Items still listed under **Needs your decision** go in the proposal's flags: each is archived as an open point in Current state unless the user settles it in the reply.

**Promotions:**
- **Decisions → the architecture doc.** From `<phase>/design.md`, take decisions that shape the project beyond this phase (architecture, conventions, libraries), not phase-local ones. Add each to a `## Decisions` section as a single line with its reason; if the doc already records decisions another way (e.g. one file per ADR), follow that format. Update an existing line rather than adding a contradicting one.
- **Requirements → the requirements doc.** From `<phase>/spec.md`, take requirements that describe lasting behavior; skip one-off setup or migration steps and dropped stubs (headings marked `(dropped <date>)`). Adjust them for the walkthrough's "Deviations from spec", so the file says what was built. Write plain statements grouped under `## <Area>` headings, or match an adopted doc's structure. When a new requirement changes an existing entry, **replace** it; never keep both. If the file doesn't exist, create it at the block's path with `# Requirements` and a one-line note that it describes current behavior.
- Promote nothing for a phase that delivered no lasting behavior or decisions, and say so.

## 3. Propose once

Show, compactly:
1. **Promotions** as one diff (architecture + requirements). The walkthrough rewrite is summarized in a line or two, not diffed.
2. **Move:** `.spec/ongoing/<dir>` → `.spec/archive/<YYYY-MM-DD>-<dir>` (date from `date +%F`).
3. **Commit:** `docs: archive phase <N> (<slug>)`.
4. **Flags, only if any**, each with its default:
   - unticked tasks: **carried over** (default) or dropped
   - no review, or latest review is changes requested (with its round): archiving anyway is what a yes means
   - open points from Needs your decision: listed, kept as open in Current state by default

Ask once: **yes** applies everything, **stop** changes nothing. The user may also answer with edits ("yes, but drop task 4", "skip the requirements change"); apply those and go ahead without asking again.

## 4. Apply

1. Write the walkthrough and the promotions.
2. Move with **literal paths**, never computed in a subshell: `git mv .spec/ongoing/<dir> .spec/archive/<YYYY-MM-DD>-<dir>`. Create `.spec/archive/` first if needed. Outside a git repo, use `mv` and mention that history isn't tracked.
3. Commit the archived phase directory and the changed docs with explicit pathspecs (never `git add -A`). Outside git, skip.

## 5. Wrap up

A few lines: where the phase now lives, what was promoted, any carried-over tasks, one review line (`Review: approved (round <n>)`, `Review: none`, or `Review: changes requested (round <n>), archived anyway`), the commit, and `/donatello:phase-new` as the next step.
