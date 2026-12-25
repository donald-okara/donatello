---
category: testing
summary: Test results, not implementation; JUnit + Mockito, Robolectric for UI; previews count as tests; UI tests by tag through Robots
applies-to: [android]
---

# Testing

- **Test results, not behavior.** Assert on what comes out (returned values, emitted state, what's on screen), not on how it was produced. A refactor that keeps results the same must not break tests.
- Avoid interaction assertions (`verify(...)` on internal calls) unless the interaction *is* the result, such as a call to an external service.
- **Tools:** JUnit, Mockito for test doubles, Robolectric for UI tests.
- **Screenshot tests:** Google's Compose Preview Screenshot Testing, built on previews (a dedicated skill will cover setup).
- **Previews are part of testing.** See the Android UI rules for preview coverage.

## UI tests

Hard rules. The `ui-testing` skill has the detail and examples.

- **Lowest layer first.** Say which layer and why before writing the test. Logic and state is a ViewModel or use-case test, one screen is its `...Content` with fake state, and only a journey is a flow test.
- **Tags, not text.** Find elements by test tag from a `<Screen>Tags` object, named `<screen>_<element>`. Add a missing tag in the same change. Use text only when the copy is under test, and read it from the string resource.
- **One Robot per screen.** Tests go through it; flow tests never touch the compose rule directly.
- **Named scenarios.** A flow test starts from one named scenario per class, never the real backend.
- **Maestro by id.** Maestro flows select the app's elements by `id:` (the test tag), never by on-screen copy, and a build check fails on an `id:` no tag defines.
- **Never sleep.** Wait on conditions.
- **Absence only after a positive wait.** Otherwise "not shown" passes before the screen renders.
- **Production diff limited to tags.** Never change behaviour to make a test pass.
