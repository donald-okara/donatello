---
name: phase-review
description: Record a maintainer's review of a finished phase: brief, verdict, comments, appended to review.md; an approval can archive the phase in the same go.
argument-hint: "[phase] [approve | approve-archive | changes: <comments>]"
disable-model-invocation: true
---

# Review a phase

Record a maintainer's review of a phase: a brief, a verdict, and comments, appended to `<phase>/review.md`. The review is a record. Nothing in it is acted on: no tasks change, no plan changes, no code is read. Arguments: `$ARGUMENTS`

**One question at most.** The maintainer answers once (verdict and comments together) and everything after that runs without further prompts. If the arguments already carry a verdict, ask nothing.

## 1. Load

- **Phase:** the one named in the arguments, else the single directory in `.spec/ongoing/`. If there are several, ask which one. If there are none, say so and stop.
- **Ramble branch:** if the current branch is `ramble/*`, stop with "this is a ramble branch; end it with `/donatello:ramble end` or switch to main".
- **Tasks:** read `<phase>/tasks.md`. Note any unticked tasks; they make the review `(partial)` and are listed in the brief. Don't ask about them separately.

## 2. Brief

Show this in chat, about 15 lines, in this order:

1. **Goal and success criteria** from `<phase>/overview.md`.
2. From `<phase>/walkthrough.md`, the maintainer sections as they are: **Summary**, **Needs your decision**, **Deviations from spec**, **Test it yourself**, and the check command from **Evidence**. Each only if present. (An older walkthrough has **How to verify** and **Current state** instead; show those.) Open points in Needs your decision are the thing to settle in the one reply.
3. **Commits by task.** Find the phase start with `git log --format=%h --diff-filter=A -- <phase>/tasks.md`, then run `git log --oneline <start>..HEAD` and `git show --stat` per commit. Condense to files per task. Outside a git repo, skip this and say so.
4. **Unticked tasks**, by number and title, if any.
5. **Earlier round**, if `<phase>/review.md` exists with a `## Review` heading: the latest round's verdict and comments, so the maintainer can say which are resolved.

Read only the phase files and git log/stat output. Don't read source files or diffs, and don't dispatch agents.

## 3. Verdict and comments (one question)

Skip this if the arguments give a verdict (`approve`, `approve-archive`, or `changes: <comments>`; comments may follow any of them).

Otherwise end the brief with a single question, verdict and comments in one reply:
- **approve and archive** (the default when no tasks are unticked): record the round, then archive the phase
- **approve**: record the round only
- **changes requested**: record the round with the comments

Any text in the reply beyond the choice is the comments. Record each comment as one bullet in the maintainer's words, tidied for grammar and length, meaning unchanged. Claude adds no comments of its own, and nothing said here becomes a task or a plan change.

## 4. Record (no confirmation)

The reply is the approval, so write straight away:

1. **Create the file if missing:** if `<phase>/review.md` doesn't exist, build it from `../phase-new/templates/review.md` (relative to this skill's directory, HTML comments removed). Replace `<N>` in the heading with the phase number from the `phase<N>-` directory name.
2. **Round number:** one above the highest `## Review <n>` heading already in the file, or 1 if there is none.
3. **Date** from `date +%F`. **Reviewer** from `git config user.name`; if it's unset or there's no git repo, write `maintainer`.
4. **Append the round** and leave every earlier round as it is:
   ```
   ## Review <n>: <verdict> (<YYYY-MM-DD>, <reviewer>)
   - <comment>
   ```
   Add ` (partial)` after the verdict if tasks were unticked. With no comments, write `- No comments.`
5. **Commit** only the phase directory: `git add <phase dir>` and `git commit -m "docs: review phase <N> (<verdict>)" -- <phase dir>`. The pathspec keeps other staged changes out; never use `git add -A`. Outside git, skip this and say so.

## 5. Next

- **approve and archive:** run `../phase-archive/SKILL.md` for this phase right away, telling it the review just recorded (round, verdict, and that unticked tasks, if any, are already known to the maintainer). Its single approval covers the rest.
- **approve:** say `/donatello:phase-archive` is next.
- **changes requested:** suggest `/donatello:phase-discuss` to revise the plan, or `/donatello:phase-run` to work the open tasks.

End with one line: the round written and its commit, and that no task, spec, design or other plan file was touched.
