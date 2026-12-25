---
name: ui-testing
description: Write or fix screen, flow and other Compose UI tests, and Maestro flows, on Android or Compose Multiplatform. Use whenever a task adds, changes or fixes a test or Maestro flow that touches Compose UI, or adds a screen that tests will need to reach.
---

# UI testing

Without these rules, agents write the most common test, not a good one, and stop when it passes once. Tests that find elements by text and wait with sleeps break on every copy change and flake on slow machines. Tags, one Robot per screen and named scenarios keep each change in one place.

The project may already have some of the pieces named below (a base Robot, a scenario type, a test rule, a shared UI timeout, a `string()` helper). Look for them first and use them under their existing names. Create one only when it is missing, and put it where the project keeps shared test code.

## Rules, in order of impact

### 1. Pick the layer first

Say which layer the test belongs to, and why, before writing it. Use the lowest layer that can catch the bug.

| The job | Test | Where |
|---|---|---|
| Logic and state | ViewModel or use-case unit test, plain JUnit | next to the class |
| One component | Component test on its semantics, no Robot | the component's module |
| One screen | The stateless `...Content` composable with fake state and callbacks, driven by its Robot | the feature module |
| A journey | Flow test: real navigation graph and DI, fake backend, one scenario per class | the app module |
| The API contract | Fakes and JSON fixture tests, not a UI test | the data module |
| How it looks | Previews or screenshot tests | where the project keeps them |

Prefer JVM tests (Robolectric, `src/test`). On-device tests and Maestro are for what the JVM can't do: hardware, system UI, real maps.

A bug in what the state *is* (a counter, a validation, a mapping) is a ViewModel or use-case test, even when the report describes it as something seen on screen.

### 2. Find elements by test tag

- Each screen has a `<Screen>Tags` object next to it. Name tags `<screen>_<element>`:

  ```kotlin
  object CheckoutTags {                       // next to CheckoutContent.kt
      const val TOTAL = "checkout_total"      // <screen>_<element>
      const val PAY = "checkout_pay"
      const val ERROR = "checkout_error"
  }
  ```

- A tag that's missing is added to the screen in the same change.
- Never find by index, display text or content description. Find by text only when the wording is what's under test.
- Assert copy through the string resource (`string(R.string.…)` or the project's equivalent), never a literal.
- Component tests are the exception: they may find by the text or description they pass in, because that's an input, not app copy.
- A component that puts `modifier` on an outer container (text fields, banners, bars) takes a `testTag` parameter instead.
- Put the tag on the clickable or merged node itself. A merged parent hides its children's tags and makes `hasAnyDescendant(...)` miss.
- The same tags are what Maestro flows select by (rule 7).

### 3. Drive the screen through its Robot

- One Robot per screen, extending the project's base Robot. Tests say what; Robots know how.
- Every step returns the Robot (`= apply { }`), or the Robot of the screen it leads to.
- A Robot's first step waits for its screen, so tests add no waits of their own.
- Flow tests never call `composeRule.onNode…` directly. If a step is missing, add it to the Robot, so helpers build up instead of being copied.

```kotlin
class CheckoutRobot(private val compose: ComposeTestRule) {
    fun waitForScreen() = apply {
        compose.waitUntilExactlyOneExists(hasTestTag(CheckoutTags.PAY), UI_TIMEOUT_MILLIS)
    }
    fun pay() = apply { compose.onNodeWithTag(CheckoutTags.PAY).performClick() }
    fun assertPaymentDeclinedShown() = apply {
        compose.waitUntilExactlyOneExists(hasTestTag(CheckoutTags.ERROR), UI_TIMEOUT_MILLIS)
        compose.onNodeWithTag(CheckoutTags.ERROR).assertTextEquals(string(R.string.checkout_payment_declined))
    }
}
```

`UI_TIMEOUT_MILLIS` stands for the project's shared timeout.

### 4. Start from a named scenario

- A flow test starts from a named scenario (an object in the project's scenario type) that sets up the fakes, storage and signed-in state. Never the real backend.
- One scenario per test class. A different starting state means a new class (`CheckoutOfflineFlowTest`).
- Reuse the scenario's constants (ids, names) instead of repeating literals.
- Build scenarios from the same fixtures and fakes as the API contract tests, so they can't drift from what the backend sends.

```kotlin
@get:Rule val app = AppFlowRule(Scenario.CartWithOneItem)   // the project's rule and scenario type

@Test fun declinedCardShowsError() {
    app.launch()
    CheckoutRobot(app.compose).waitForScreen().pay().assertPaymentDeclinedShown()
}
```

### 5. Never sleep

- Wait on conditions: `waitUntil`, `waitUntilExactlyOneExists`, `waitUntilDoesNotExist`, or the project's wrappers around them, with the shared timeout.
- No sleeps, no coroutine delays, no fixed timeouts of your own.

### 6. Assert meaning, not existence

- Check what the user sees: "the payment-declined error is shown", not "an error exists".
- Check for absence only after a positive wait for something that appears once the data has loaded. Otherwise "not shown" passes before the screen renders. Do it inside the Robot.
- Lazy lists compose only the visible rows. Check presence with `performScrollToNode(...)` on the list's tag, and absence by asserting the scroll fails. Never count nodes.
- Don't write a test whose only assertion is that a root exists.

### 7. Maestro flows select by `id:`, never by copy

Maestro (on-device flows, usually under `.maestro/` or `<app>/maestro/`) reads the same tags when the app root sets `testTagsAsResourceId = true`, so a wording change doesn't break the device suite either.

If the app root doesn't set it yet, add `Modifier.semantics { testTagsAsResourceId = true }` to the root composable that's already there (or wrap the content in a plain `Box` that carries only that modifier). Don't restructure the root while you're there: adding a `Surface`, theme or padding changes what the user sees, so it isn't a tags-only change even when another rule asks for it. Mention that gap in your report as a separate change instead.

- Select the app's own elements with `id:` and the tag value (`tapOn: {id: "checkout_pay"}`, `assertVisible: {id: "checkout_error"}`), never with on-screen copy (`tapOn: "Pay"`). Add the tag to the screen in the same change if it's missing.
- Text stays only for what the app doesn't own: seeded or fixture data (a name, a count from the scenario) and system UI (permission dialogs, the autofill sheet).
- To check a value, pair `id:` with `containsDescendants: [{text: ...}]`. On a device the text sits on a child of the tagged node, so `id:` plus `text:` on one selector never matches.
- Put the tag on the clickable or merged node. Maestro reads the merged tree, so a tag on a child of a merged card is invisible to it.
- Windows outside the main scaffold (bottom sheets, dialogs, popups) don't inherit `testTagsAsResourceId`; set it on their content.
- An `id:` is a regex, so `"a|b"` selects either tag. Each part still has to be a real tag.
- Keep a build check that every `id:` in the flows exists as a tag value in production code, so a renamed tag fails the build instead of the nightly device run. If the project has none, add one: a small verification task (Gradle or a script the CI runs) that collects each `id:` value from the flow YAML, splits it on `|`, and fails listing `file:line tag` for each value that no `<Screen>Tags` object defines. Run it after editing a flow.
- Wait with `extendedWaitUntil` or `scrollUntilVisible`, never a fixed wait. Put shared steps (sign-in, open a screen) in subflows.
- Check every flow you changed with `maestro check-syntax <file>`. Running flows needs a device: ask first, and leave that to the main session (see the `device-screenshots` skill if the project has it).

## Gotchas

- **A tap that sometimes doesn't land.** If a flow test's tap on a screen that should navigate away is occasionally lost, don't add a sleep or copy a retry loop into each test. Give the Robot one shared helper: wait for the element, tap, and tap again only while the element is still there, up to a fixed small count (3), then fail with a message that names the element ("Tapped the Pay button 3 times but it is still on Checkout"). Screen tests, where the element stays, use a plain single tap. Maestro has the same tool built in (`retryTapIfNoChange`); prefer it over a `repeat` loop.

- Looping animations keep the test clock busy: set `mainClock.autoAdvance = false` and advance by hand.
- Long screens and lists may need a taller Robolectric window (`@Config(qualifiers = "w411dp-h2000dp")`).
- Test results, not interactions. Don't `verify` internal calls; use fakes and override only what the test needs.

## Before you finish

- Run the class 3 times with `--rerun` (otherwise Gradle reports it up to date and skips it), with output in a scratch file outside the repo, then grep the log for failures: `./gradlew :<module>:testDebugUnitTest --tests "*<ClassName>" --rerun > <scratch>/run.log 2>&1`.
- Break the feature on purpose (change the copy, drop the error branch), watch the test fail on the line you expect, then revert and check `git diff` is clean of the break.
- Production changes are limited to tags, tag parameters and `testTagsAsResourceId`. Never change behaviour or looks to make a test pass, and don't fix unrelated rule gaps in the same change; list them instead.
- Report the layer and why, the scenario, and what you broke.

## For reviewers

The rules make tests clean, not right. Check:
- Is this the risky part of the screen, or what was easy to reach?
- Do the assertions check meaning? Is every absence check guarded by a positive wait?
- Is the production diff limited to tags?
- Is the scenario realistic, and built from the shared fixtures?
