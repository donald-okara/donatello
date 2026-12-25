#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
PIN_FLOW_HARNESS=1 bash "$root/evals/_lib/android-pin.sh"
bash "$root/evals/_lib/rules.sh" "$root"
bash "$root/evals/_lib/skills.sh" "$root" ui-testing
# One existing Maestro flow, written the old way (by on-screen copy), and no tag check yet.
mkdir -p .maestro/flows
cat > .maestro/config.yaml <<'K'
flows:
  - flows/*
K
cat > .maestro/flows/unlock-correct-pin.yaml <<'K'
appId: ke.pesa
---
# A user with PIN 1234 unlocks the app and lands on Home.
- launchApp:
    clearState: true
- tapOn: "PIN"
- inputText: "1234"
- tapOn: "Unlock"
- extendedWaitUntil:
    visible: "Balance"
    timeout: 10000
- takeScreenshot: 01-home
K
cat >> README.md <<'K'
Device flows: Maestro, in `.maestro/flows/` (run on a phone with `maestro test .maestro/flows`; no device in CI yet).
K
