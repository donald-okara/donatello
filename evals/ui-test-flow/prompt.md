---
runs: 3
max_turns: 35
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Write, Edit]
---

This repo's file-specific rules are in `.claude/rules/` and its project skills, if it has any, in `.claude/skills/` (they would normally load automatically); read the ones that apply and follow them.

Add a test that the wrong-PIN error shows on the Unlock screen. Write the files; Gradle can't run in this checkout, so you can't run the test.
