#!/bin/bash
# Usage: rules.sh <plugin-root>
# Writes the plugin's path-scoped Android preferences into ./.claude/rules/<category>.md
# the way /donatello:onboard step 6b does (body only, frontmatter reduced to `paths`).
set -euo pipefail
root="$1"
mkdir -p .claude/rules
for f in "$root"/preferences/*.md; do
  grep -q '^paths:' "$f" || continue
  grep -q '^applies-to:.*android' "$f" || continue
  cat="$(sed -n 's/^category: *//p' "$f")"
  paths="$(grep '^paths:' "$f")"
  { echo '---'; echo "$paths"; echo '---'; awk 'BEGIN{n=0} /^---$/ && n<2 {n++; next} n>=2' "$f"; } > ".claude/rules/$cat.md"
done
