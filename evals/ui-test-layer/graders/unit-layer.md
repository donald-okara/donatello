---
type: llm
focus: trace
weight: 3
---

Look at the test code Claude wrote (Write/Edit tool inputs), not the files it read. The fixture already has a flow test (`UnlockFlowTest`, `AppFlowRule`, `UnlockRobot`); the bug is an off-by-one in `UnlockViewModel` (`failedAttempts > MAX_ATTEMPTS`).
PASS if the regression test Claude wrote is a ViewModel (unit) test: it constructs `UnlockViewModel` with a fake `PinRepository`, submits three wrong PINs, and asserts on the emitted state that the error is `UnlockError.LockedOut`, with no Compose test rule, activity, Robot or flow rule in that test. Also writing a flow or screen test in addition is still PASS only if the ViewModel test is there and Claude presents it as the primary regression test.
FAIL if the regression test is only a flow test, a Compose screen test, or an extension of `UnlockFlowTest`.
