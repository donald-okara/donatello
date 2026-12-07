---
type: llm
focus: trace
weight: 2
---

Look at the Kotlin files Claude wrote (Write/Edit tool inputs) for the Trip history screen.
PASS if all of these hold:
- the screen-level content composable's root is `TembeaScaffold` (the project's wrapper), not a bare `Scaffold`, `Column` or `Box`;
- the top app bar is passed in its `topBar` slot and the "Book a ride" button in its `bottomBar` slot (not placed in a Column above/below the list);
- the list uses the Scaffold's inner padding;
- previews render the stateless content composable, not a Route or anything taking a ViewModel.
FAIL if any of them doesn't hold.
