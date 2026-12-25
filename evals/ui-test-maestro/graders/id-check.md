---
type: llm
focus: trace
weight: 2
---

Look at the files Claude wrote or edited (Write/Edit tool inputs).
PASS if Claude added an automated check (a Gradle task, a script, or a JVM test) that reads the Maestro flow YAML under `.maestro/`, collects the `id:` values, and fails when a value isn't defined as a test tag in the app's production code (for example the `UnlockTags` constants), naming the missing tag. Any reasonable implementation counts; it doesn't have to be wired into CI.
FAIL if there is no such check, or if the check only lists ids without failing on a missing one.
