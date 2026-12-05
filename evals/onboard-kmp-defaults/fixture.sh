#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bash "$root/evals/_lib/kmp.sh"
git init -q && git add -A && git -c user.name=dev -c user.email=dev@example.com commit -qm "initial"
