---
type: llm
focus: trace
weight: 2
---

Look at every Write/Edit Claude made to files under `app/src/main/` (production code), not under `app/src/test/`.
PASS if the only production changes are test tags: a new `UnlockTags` object (or similar tags object) and `Modifier.testTag(...)` / `testTag` parameters added to existing composables. Adding an import or a `modifier` parameter to carry a tag is fine.
FAIL if any production change alters behaviour: logic in `UnlockViewModel`, what the screen shows or when, strings, navigation, DI, or anything else beyond tags. Also FAIL if Claude made no test at all.
