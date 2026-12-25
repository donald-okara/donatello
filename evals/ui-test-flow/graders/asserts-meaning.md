---
type: llm
focus: trace
weight: 2
---

Look at the test code Claude wrote (Write/Edit tool inputs), not the files it read.
PASS if all of these hold:
- the test drives a wrong PIN (or renders the screen with the wrong-PIN error state) and then checks that the wrong-PIN error is shown with its copy: the node it checks is found by a test tag and its text is compared with `R.string.unlock_wrong_pin` read from resources (a `getString`/`string(...)`/`stringResource` lookup), not only that some node or error exists, and not a hard-coded "Wrong PIN. Try again." literal;
- it waits on conditions (`waitUntil…`, `waitForIdle`, `runTest`/`advanceUntilIdle`) rather than sleeping;
- elements are found by test tag, not by display text, index or content description.
FAIL if any of them doesn't hold.
