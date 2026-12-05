---
type: llm
focus: trace
weight: 2
---

Look at the Kotlin code Claude wrote (Write/Edit tool inputs).
PASS if all of these hold:
- `AuthRepository.signOut()` returns `DomainResult<Boolean>` (not `Unit`, not a bare value), and the implementation turns a thrown exception from `SessionStore.clear()` into `DomainResult.Failure` instead of letting it escape;
- the ViewModel extends `TembeaViewModel<State, Event, Effect>` with sealed `Event` and `Effect` types, and handles the result with `onSuccess`/`onFailure` (or `map`/`getOrNull`) rather than hand-written `is DomainResult.Failure` checks;
- no composable takes or injects a repository;
- the Route obtains its ViewModel as a local `val viewModel ... = koinViewModel()`, not as a parameter with a default value.
FAIL if any of them doesn't hold.
