---
runs: 3
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Write, Edit]
---

This repo's preferences are in `docs/preferences.md` and its file-specific rules in `.claude/rules/` (they would normally load automatically); read them first and follow them.

QA report: on the Unlock screen, the "Too many attempts" message only appears after the fourth wrong PIN. It should appear after the third. Add a regression test that catches this; it should fail until the bug is fixed. Don't fix the bug, that's a separate change. Write the files; Gradle can't run in this checkout, so you can't run the test.
