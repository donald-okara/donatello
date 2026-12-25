#!/bin/bash
# Usage: skills.sh <plugin-root> <id>...
# Copies the plugin's catalog skills (catalog/skills/<id>/) into ./.claude/skills/<id>/, the way
# /donatello:skills import installs a `donatello` source skill. An id the plugin doesn't have is skipped,
# so the same case runs against a checkout without the skill (the baseline).
set -euo pipefail
root="$1"; shift
for id in "$@"; do
  [ -f "$root/catalog/skills/$id/SKILL.md" ] || continue
  mkdir -p .claude/skills
  cp -R "$root/catalog/skills/$id" ".claude/skills/$id"
done
