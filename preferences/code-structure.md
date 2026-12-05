---
category: code-structure
summary: Result wrappers from network to ViewModel; one MVI ViewModel base; only ViewModels touch repositories; Route-local ViewModels; a folder per screen
applies-to: [android]
paths: ["**/*.kt"]
---

# Code structure

## Results all the way up
- Every network call, repository function and ViewModel action returns the project's result wrapper (e.g. `NetworkResult<T>` at the network layer, `DomainResult<T>` in domain and data). Never a bare value or `Unit`.
- An action with no payload (sign out, save, delete) returns `Boolean` inside the wrapper: `Success(true)` when it worked, `Failure(error)` when it didn't. It carries through data source → repository → ViewModel.
- A local computation that can fail (parsing, building a URL from config) also returns the wrapper instead of throwing.
- Handle results with the wrapper's helpers (`onSuccess`, `onFailure`, `map`, `getOrNull`), not hand-written `is Failure` checks. Add a missing helper to the wrapper rather than branching by hand.

## ViewModels
- Every ViewModel extends the project's one MVI base (`<Project>ViewModel<XUiState, XEvent, XEffect>`): state via `setState { copy(...) }`, one-off effects via `sendEffect(...)`, input via `onEvent(event)`. No plain `ViewModel()` with ad-hoc `StateFlow`s.
- `XUiState.kt` holds the state data class, `sealed interface XEvent` and `sealed interface XEffect`. Keep the sealed interfaces even when empty.
- Composables never touch repositories or use cases (no `koinInject<XRepository>()`, no injected repository parameters). Only ViewModels do.
- A Route gets its ViewModel as a local variable (`val viewModel: XViewModel = koinViewModel()`, or `hiltViewModel()`), never as a function parameter with a default.

## Folders
- Each screen gets its own folder: `XRoute.kt`, `XContent.kt`, and a `viewmodel/` subfolder with `XViewModel.kt` and `XUiState.kt`. The package follows the folder, and tests mirror it.

## Layers
- Repository interfaces and their domain models live in the domain module; the `internal …Impl` lives in the data module.
- DTO ↔ domain mapping is extension functions in a `<Feature>Mappers.kt`.
- Interfaces are implemented by classes (`interface X` + `internal class XImpl`), not top-level factory functions.
- One job per interface. Split an interface that does two unrelated things.
