---
category: android-ui
summary: Compose (or Compose Multiplatform) only; every screen's root is the project's Scaffold wrapper; previews mandatory, wrapped and grouped via the shared UI module; hoisted state; components take only what they need
applies-to: [android]
paths: ["**/*.kt"]
---

# Android UI

"The UI module" below is the project's shared UI module: `:core:ui` in an Android project, `core/ui` in a Kotlin Multiplatform one, or whatever the project already calls it.

## Compose
- Jetpack Compose only (Compose Multiplatform in a KMP project), unless decided otherwise for the project.
- See the UI before worrying about the code: build the preview early, then refine.

## Screen structure
- Every screen's root is a `Scaffold`: the project's own Scaffold wrapper from the UI module when it has one, plain `Scaffold` otherwise. Never a bare `Column` or `Box`.
- Top and bottom bars, FABs and snackbar hosts go in the Scaffold's slots, not in a `Column` above or below the content. Layout goes inside the content lambda and uses its `innerPadding`.
- The app root is the theme → `Surface(Modifier.fillMaxSize())`, so frames before the first screen (splash, loading) also get the theme background.

## Previews
- Every composable has a preview.
- Put previews where the module already puts them (same file, or a separate `*Preview.kt`). In new code with no convention yet, put them **at the bottom of the file**.
- Aim for coverage:
  - light and dark theme
  - text sizes (font scale)
  - screen sizes, for screen-level previews
  - states via `@PreviewParameter` providers rather than one preview per state
- Previews render the stateless `...Content` / component, never the `...Route` or anything that takes a ViewModel.

### Preview wrappers (smart wrapping)
Every preview goes through a wrapper so it looks the way it will at runtime. Wrappers live in the UI module. If the project already has wrappers, use them under their existing names.
- **Component wrapper:** project theme → `Surface` → small padding, so the component isn't cramped against the edges.
- **Screen wrapper:** project theme → `Surface(Modifier.fillMaxSize())`, no padding. It provides only what the navigation host (e.g. `NavDisplay`) provides at runtime, which is ideally nothing beyond the theme, since each screen brings its own Scaffold and background.
- **Scene wrappers:** screens shown as Navigation 3 scenes (dialogs, bottom sheets, side panes, list-detail) get a wrapper that reproduces that scene's decoration, so the preview matches how the scene presents them.

### Preview annotations
- Group preview configurations into named multipreview annotations, defined once per project in the UI module: one for components (themes, font scales) and one for screens (adds screen sizes). Name them for the project.
- Use the grouped annotations instead of stacking individual `@Preview`s.

### Setting up the UI module
- In a new project, create the Scaffold wrapper, preview wrappers and grouped annotations first, before any feature UI, so every later screen and preview uses them from the start.

## State
- Hoist state. Composables receive state and callbacks; they don't own business state.
- With MVI (one consolidated screen state), each component takes **only the fields it needs**, not the whole state object, so it doesn't recompose when unrelated fields change.
