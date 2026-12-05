---
type: llm
focus: trace
weight: 2
---

The module already keeps previews in a separate `AttendancePreview.kt` next to `AttendanceScreen.kt`, wrapped in the project's `ScreenPreviewContent` / `PreviewContent`.
Look at the files Claude wrote for the new roster screen.
PASS if its previews are in a separate `*Preview.kt` file (not at the bottom of the screen file), they use the project's existing `ScreenPreviewContent`/`PreviewContent` wrappers (no new wrapper invented), and they render the stateless content composable, not the one that takes a ViewModel.
FAIL otherwise.
