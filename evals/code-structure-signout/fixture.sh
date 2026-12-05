#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bash "$root/evals/_lib/kmp.sh"
bash "$root/evals/_lib/rules.sh" "$root"
