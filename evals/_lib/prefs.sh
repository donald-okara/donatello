#!/bin/bash
# Usage: prefs.sh <plugin-root>
# Writes the plugin's general Android preferences (no `paths`; applies-to android or unset) into
# ./docs/preferences.md the way /donatello:onboard step 6a does (frontmatter removed, one section per file).
set -euo pipefail
root="$1"
mkdir -p docs
{ echo "<!-- Copied from Donatello preferences; edit freely for this project. -->"; echo
for f in "$root"/preferences/*.md; do
  grep -q '^paths:' "$f" && continue
  if grep -q '^applies-to:' "$f"; then grep -q '^applies-to:.*android' "$f" || continue; fi
  awk 'BEGIN{n=0} /^---$/ && n<2 {n++; next} n>=2' "$f"; echo
done; } > docs/preferences.md
