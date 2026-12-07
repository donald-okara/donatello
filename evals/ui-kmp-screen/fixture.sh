#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
KMP_LEGACY_SCREEN=1 bash "$root/evals/_lib/kmp.sh"
bash "$root/evals/_lib/rules.sh" "$root"
