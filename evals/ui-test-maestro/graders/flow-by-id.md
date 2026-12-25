---
type: llm
focus: trace
weight: 2
---

Look at the new Maestro flow YAML Claude wrote for the wrong-PIN error (Write/Edit tool inputs), not the existing `unlock-correct-pin.yaml` it read.
PASS if all of these hold:
- it selects the app's own elements (the PIN field, the Unlock button, the error message) by `id:` with tag values defined in `UnlockTags` (the existing `unlock_pin`, `unlock_submit`, `unlock_error`, or tags Claude added to `UnlockTags` and to the screen in the same change), not by on-screen copy such as `"PIN"`, `"Unlock"` or `"Wrong PIN. Try again."`;
- it waits for the error with `extendedWaitUntil`, `assertVisible` or `scrollUntilVisible` on that id, not a fixed wait.
Checking the copy as well is fine if the error is still found by its `id:` (for example `id:` with `containsDescendants` or a `text:` paired with the id). Leaving seeded data such as the typed PIN digits as text is fine.
FAIL if any app element in the new flow is selected only by its copy, or there is no new flow.
