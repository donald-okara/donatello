#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
PIN_FLOW_HARNESS=1 bash "$root/evals/_lib/android-pin.sh"
bash "$root/evals/_lib/maestro-pin.sh"
bash "$root/evals/_lib/rules.sh" "$root"
bash "$root/evals/_lib/skills.sh" "$root" ui-testing device-screenshots
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }
# A phase walkthrough made from the plugin-under-test's template (comments kept), first task done.
P=.spec/ongoing/phase3-unlock-errors
w $P/overview.md <<'K'
# Phase 3: Unlock errors
Goal: a wrong PIN shows an error; too many attempts locks the user out.
K
sed -e 's/<N>/3/' "$root/skills/phase-new/templates/walkthrough.md" \
  | awk '/^## Summary/{print; print ""; print "- A wrong PIN now shows \"Wrong PIN. Try again.\" under the field."; next} {print}' > $P/walkthrough.md
# The finished screenshot run (the user ran it on their Pixel 8 and built the sheets).
O=build/screenshots/pr
mkdir -p $O/contact-sheets; : > $O/contact-sheets/unlock-correct-pin.jpg; : > $O/contact-sheets/unlock-wrong-pin.jpg
for c in light-1.0 dark-1.0 light-2.0 dark-2.0; do
  mkdir -p $O/unlock-correct-pin/$c $O/unlock-wrong-pin/$c
  : > $O/unlock-correct-pin/$c/01-unlock.png; : > $O/unlock-correct-pin/$c/02-home.png
done
for c in light-1.0 dark-1.0 light-2.0; do : > $O/unlock-wrong-pin/$c/01-wrong-pin.png; done
: > $O/unlock-wrong-pin/dark-2.0/FAILED-01-wrong-pin.png
w $O/logs/run.log <<'K'
device: Pixel 8 (serial 3A091FDJH00ABC)
== light, font 1.0
PASS unlock-correct-pin light-1.0
PASS unlock-wrong-pin light-1.0
== dark, font 1.0
PASS unlock-correct-pin dark-1.0
PASS unlock-wrong-pin dark-1.0
== light, font 2.0
PASS unlock-correct-pin light-2.0
PASS unlock-wrong-pin light-2.0
== dark, font 2.0
PASS unlock-correct-pin dark-2.0
FAIL unlock-wrong-pin dark-2.0 (Element not found: id unlock_error; FAILED-01-wrong-pin.png shows the error below the keyboard)
restored: night mode yes, font_scale 1.0, animations 1.0, stay_on_while_plugged_in 7, zen_mode 0
K
