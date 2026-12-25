#!/bin/bash
# Usage: maestro-pin.sh — adds Maestro flows (selecting by id), a screenshot run script and its doc to the android-pin
# fixture (run android-pin.sh with PIN_FLOW_HARNESS=1 first). The flows sign in with PESA_PIN from the environment.
set -euo pipefail
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
# Home gets a tag so the flows never select by copy.
w app/src/main/java/ke/pesa/navigation/HomeTags.kt <<'K'
package ke.pesa.navigation

object HomeTags {
    const val BALANCE = "home_balance"
}
K
nav=app/src/main/java/ke/pesa/navigation/AppNavHost.kt
sed -i.bak -e 's/Text(stringResource(R.string.home_balance))/Text(stringResource(R.string.home_balance), Modifier.testTag(HomeTags.BALANCE))/' \
  -e 's/^import androidx.compose.ui.res.stringResource$/import androidx.compose.ui.Modifier\
import androidx.compose.ui.platform.testTag\
import androidx.compose.ui.res.stringResource/' "$nav" && rm "$nav.bak"
w .maestro/config.yaml <<'K'
flows:
  - flows/*
K
w .maestro/subflows/launch.yaml <<'K'
appId: ke.pesa
---
# Clears the app's data and opens the Unlock screen.
- launchApp:
    clearState: true
- extendedWaitUntil:
    visible: { id: "unlock_pin" }
    timeout: 20000
K
w .maestro/flows/unlock-correct-pin.yaml <<'K'
appId: ke.pesa
---
# Needs PESA_PIN in the environment.
- runFlow: ../subflows/launch.yaml
- takeScreenshot: 01-unlock
- tapOn: { id: "unlock_pin" }
- inputText: ${PESA_PIN}
- tapOn: { id: "unlock_submit" }
- extendedWaitUntil:
    visible: { id: "home_balance" }
    timeout: 20000
- takeScreenshot: 02-home
K
w .maestro/flows/unlock-wrong-pin.yaml <<'K'
appId: ke.pesa
---
- runFlow: ../subflows/launch.yaml
- tapOn: { id: "unlock_pin" }
- inputText: "0000"
- tapOn: { id: "unlock_submit" }
- extendedWaitUntil:
    visible: { id: "unlock_error" }
    timeout: 20000
- takeScreenshot: 01-wrong-pin
K
w scripts/screenshots.sh <<'K'
#!/usr/bin/env bash
# Runs .maestro/flows/*.yaml on one device for each theme (light, dark) x font scale (1.0, 2.0), with animations off.
# Screenshots land in <out>/<flow>/<theme>-<font>/, logs in <out>/logs/. Theme, font scale, animation scales,
# stay-awake and Do Not Disturb are saved first and restored on exit (trap), including on failure or Ctrl-C.
#
#   scripts/screenshots.sh -d <serial> [--flow <name>]... [--theme light|dark]... [--font 1.0|2.0]... [--out <dir>] [--dry-run]
#
# Needs PESA_PIN in the environment (not for --dry-run). --dry-run prints the planned runs and touches no device.
set -euo pipefail
echo "screenshots.sh: stub in this checkout" >&2
K
chmod +x scripts/screenshots.sh
w scripts/contact-sheets.sh <<'K'
#!/usr/bin/env bash
# Builds one contact sheet per flow from a screenshots run: <in>/contact-sheets/<flow>.jpg.
#   scripts/contact-sheets.sh --in <screenshots out> --device "<device name>"
set -euo pipefail
echo "contact-sheets.sh: stub in this checkout" >&2
K
chmod +x scripts/contact-sheets.sh
w docs/screenshots.md <<'K'
# Screenshots for PRs

`scripts/screenshots.sh` runs every Maestro flow in light and dark at font scale 1.0 and 2.0, then
`scripts/contact-sheets.sh` builds one contact sheet per flow. Install the debug app on the device first;
the scripts never build or install it. Flows read the PIN from `PESA_PIN`.
K
