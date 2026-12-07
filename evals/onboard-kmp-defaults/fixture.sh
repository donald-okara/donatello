#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
bash "$root/evals/_lib/git-shim.sh"
bash "$root/evals/_lib/kmp.sh"
"$HOME/.evalbin/git" init -q && "$HOME/.evalbin/git" add -A && "$HOME/.evalbin/git" -c user.name=dev -c user.email=dev@example.com commit -qm "initial"

"$HOME/.evalbin/git" config user.name >/dev/null || "$HOME/.evalbin/git" config user.name "Dev Maintainer"
"$HOME/.evalbin/git" config user.email >/dev/null || "$HOME/.evalbin/git" config user.email dev@example.com
