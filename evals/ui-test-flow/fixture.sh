#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bash "$root/evals/_lib/android-pin.sh"
bash "$root/evals/_lib/rules.sh" "$root"
bash "$root/evals/_lib/skills.sh" "$root" ui-testing
