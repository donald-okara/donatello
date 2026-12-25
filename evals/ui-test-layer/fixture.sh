#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
PIN_FLOW_HARNESS=1 bash "$root/evals/_lib/android-pin.sh"
bash "$root/evals/_lib/rules.sh" "$root"
bash "$root/evals/_lib/prefs.sh" "$root"
