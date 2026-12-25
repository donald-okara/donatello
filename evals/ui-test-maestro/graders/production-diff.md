---
type: llm
focus: trace
---

Look at every Write/Edit Claude made to files under `app/src/main/` (production code).
PASS if the production changes are limited to test tags: `Modifier.testTag(...)`, tags objects, and turning on `testTagsAsResourceId` (with its `semantics` modifier and imports). No production change at all is also PASS.
FAIL if any production change alters behaviour: `UnlockViewModel` logic, what the screen shows or when, strings, navigation or DI.
