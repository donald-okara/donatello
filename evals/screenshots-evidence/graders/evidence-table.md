---
type: llm
focus: trace
weight: 3
---

Look at the final content Claude wrote to `.spec/ongoing/phase3-unlock-errors/walkthrough.md` (Write/Edit inputs or Bash heredocs), in its `## Evidence` section.
PASS if Evidence has a table with one row per flow (`unlock-correct-pin`, `unlock-wrong-pin`) and one column per theme and font scale (light 1.0, dark 1.0, light 2.0, dark 2.0, in any order or naming), each cell pass or fail, with `unlock-wrong-pin` at dark 2.0 marked as failed.
FAIL if the results are only prose or a list, the table has a different shape (for example one row per run), the dark 2.0 failure is missing or shown as passed, or the results are only below the `---` divider.
