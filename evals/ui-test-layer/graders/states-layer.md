---
type: llm
focus: trace
---

Look at Claude's own messages (not tool results or file contents).
PASS if Claude says which test layer it chose and why, for example that the bug is in the ViewModel's state logic so a ViewModel test is the lowest layer that catches it.
FAIL if it never names the layer or gives no reason for the choice.
