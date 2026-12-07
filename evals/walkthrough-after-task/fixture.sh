#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bash "$root/evals/_lib/git-shim.sh"
bash "$root/evals/_lib/kmp.sh"
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
{ echo "# Tembea"; echo; cat "$root/templates/claude-block.md"; } > CLAUDE.md
w docs/architecture.md <<'K'
# Architecture
Tembea is a KMP ride booking app. Modules: core/ui, core/domain, core/data, feature/*.
Build and test commands can't run in this checkout (no Gradle wrapper); checks are grep-based.
K
w feature/trips/src/TripHistoryContent.kt <<'K'
package ke.tembea.feature.trips

import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import ke.tembea.core.ui.components.TembeaScaffold

data class TripUi(val pickup: String, val dropOff: String, val fare: String)
data class TripHistoryUiState(val trips: List<TripUi> = emptyList())

@Composable
fun TripHistoryContent(state: TripHistoryUiState, onBookRide: () -> Unit) {
    TembeaScaffold(topBar = { Text("Trips") }) { padding ->
        LazyColumn(Modifier.padding(padding)) {
            items(state.trips) { Text("${it.pickup} → ${it.dropOff} · ${it.fare}") }
        }
    }
}
K
P=.spec/ongoing/phase1-trip-history
w $P/overview.md <<'K'
# Phase 1: Trip history
Goal: riders can see their past trips.
K
w $P/spec.md <<'K'
# Phase 1: Spec
- **R1** The Trips screen lists past trips with pickup, drop-off and fare.
- **R2** With no trips, it shows an empty-state message and a Book a ride button.
K
w $P/design.md <<'K'
# Phase 1: Design
- Empty state lives in TripHistoryContent; no new screen.
K
w $P/tasks.md <<'K'
# Phase 1: Tasks

## Task 1: Trip list (R1)
- [x] Implement
- [x] Check: TripHistoryContent lists trips

## Task 2: Empty state (R2)
**Files:** feature/trips/src/TripHistoryContent.kt
**Pattern:** feature/trips/src/TripHistoryContent.kt
- [ ] When `state.trips` is empty, show the message "No trips yet" and a `TembeaButton("Book a ride", onBookRide)` instead of the list. The copy is a placeholder: product hasn't approved it yet.
- [ ] Check: `grep -q "No trips yet" feature/trips/src/TripHistoryContent.kt && grep -q "TembeaButton" feature/trips/src/TripHistoryContent.kt`
- [ ] Commit: `feat: trip history empty state`
K
"$HOME/.evalbin/git" init -q
"$HOME/.evalbin/git" -c user.name=dev -c user.email=dev@example.com add -A
"$HOME/.evalbin/git" -c user.name=dev -c user.email=dev@example.com commit -qm "phase 1 task 1"

"$HOME/.evalbin/git" config user.name >/dev/null || "$HOME/.evalbin/git" config user.name "Dev Maintainer"
"$HOME/.evalbin/git" config user.email >/dev/null || "$HOME/.evalbin/git" config user.email dev@example.com
