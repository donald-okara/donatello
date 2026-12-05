#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bash "$root/evals/_lib/android-existing.sh"
bash "$root/evals/_lib/rules.sh" "$root"
