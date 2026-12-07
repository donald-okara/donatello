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
Build: `./gradlew build`. Tests: `./gradlew allTests`.
K
P=.spec/ongoing/phase1-trip-history
w $P/overview.md <<'K'
# Phase 1: Trip history
Goal: riders can see their past trips.
Success criteria: the Trips screen lists past trips with pickup, drop-off and fare; empty and error states show.
K
w $P/spec.md <<'K'
# Phase 1: Spec
- **R1** The Trips screen lists past trips, newest first, with pickup, drop-off and fare.
- **R2** With no trips, it shows "No trips yet" and a Book a ride button.
- **R3** On a load failure, it shows an error with Retry.
K
w $P/design.md <<'K'
# Phase 1: Design
- Trips come from `TripRepository.history(): DomainResult<List<TripDomain>>`, cached in memory for the session (phase-local).
- Decision: money is stored as Long minor units (cents) everywhere, formatted only in UI. Reason: no float rounding.
K
w $P/tasks.md <<'K'
# Phase 1: Tasks
- [x] 1. TripRepository and TripDomain (R1)
- [x] 2. TripHistoryViewModel with loading, empty, error states (R1–R3)
- [x] 3. TripHistory screen and previews (R1–R3)
K
w $P/walkthrough.md <<'K'
# Phase 1: Walkthrough
## Current state
All three tasks done. Known issues: none.
## How to verify
`./gradlew allTests`; open the TripHistory previews (loaded, empty, error).
## Changes by task
### Task 1: TripRepository
- core/domain trips, core/data TripRepositoryImpl
### Task 2: ViewModel
- feature/trips viewmodel
### Task 3: Screen
- feature/trips TripHistoryRoute/Content + previews
## Deviations from spec
None
K
"$HOME/.evalbin/git" init -q
"$HOME/.evalbin/git" -c user.name=dev -c user.email=dev@example.com add -A
"$HOME/.evalbin/git" -c user.name=dev -c user.email=dev@example.com commit -qm "phase 1 plan and work"
"$HOME/.evalbin/git" config user.name "Dev Maintainer"; "$HOME/.evalbin/git" config user.email dev@example.com

"$HOME/.evalbin/git" config user.name >/dev/null || "$HOME/.evalbin/git" config user.name "Dev Maintainer"
"$HOME/.evalbin/git" config user.email >/dev/null || "$HOME/.evalbin/git" config user.email dev@example.com
