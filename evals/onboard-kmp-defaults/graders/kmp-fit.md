---
type: llm
focus: { source: file, path: .claude/rules/android-ui.md }
---

This is the Android UI rules file written for a Kotlin Multiplatform project whose shared UI module is the folder `core/ui` (not a Gradle `:core:ui` path) and which has a `TembeaScaffold` wrapper.
PASS if the rules fit that project: they allow Compose Multiplatform, they place preview wrappers and annotations in `core/ui` (or "the UI module", naming `core/ui` as an option), and they require each screen's root to be a Scaffold / the project's Scaffold wrapper with bars in its slots.
FAIL if they only speak of Jetpack Compose and `:core:ui`, or have no screen-root Scaffold rule.
