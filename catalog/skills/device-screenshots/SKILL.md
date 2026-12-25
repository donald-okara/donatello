---
name: device-screenshots
description: Run an Android app's Maestro flows on a real phone or emulator for each theme and font scale, collect the screenshots, build one contact sheet per flow for the PR, and leave the device as it was. Use when asked to take, run, rerun or fix screenshots, Maestro flows or PR screenshots on a device.
---

# Device screenshots

A screenshot run takes every Maestro flow through each theme (light, dark) and font scale (1.0 and a large one, such as 2.0). One contact sheet per flow then shows every step in every combination, so a reviewer sees the whole change at once. The run changes settings on someone's phone, so the device is the user's, and you borrow it.

The project may already have the pieces below (a run script, a contact-sheet script, a `docs/screenshots.md`). Look for them first and use them. Create one only when it's missing, and keep what you learn on the device in the project's copy of this skill.

## Rules

- **Ask before touching the device.** Running flows (`maestro test`, the run script), `adb` commands that change anything, and installing the app all need the user's OK first. Say which device, which flows, how many runs, and that flows which clear app data will clear it.
- **Subagents never touch the device.** They may only check syntax (`maestro check-syntax <file>`) and dry-run the script (`--dry-run`, `--help`). Run the device yourself, in the main session, and pass them findings (paths, what was on screen).
- **Leave the device as you found it.** Save every setting before you change it, restore it after every run or probe (in a `trap … EXIT`, so a failure or Ctrl-C still restores), and check with `adb` that it's back.
- **Credentials come from the environment only.** Flows that sign in read the account from environment variables (for example `${APP_USERNAME}`, passed with `-e`). Never write a password into a flow, a script, a log you share or a commit. If the variables aren't set, stop and ask.
- **Flows select by `id:`, never by copy** (the `ui-testing` skill has the rules), and wait on conditions, never fixed sleeps.

## Before a run

1. **Find the device:** `adb devices -l`, then pass the serial (`-s <serial>` / `--device <serial>`) to every command.
2. **Device state, done by the user:** unlocked with the screen on (a PIN lock fails every flow at step one), plugged in, not in use. Some vendors' phones refuse `settings put` over adb; don't work around that, suggest an emulator.
3. **The app:** the flows run against whatever is installed. After code changes, reinstall it (ask first) and confirm the install time with `adb shell dumpsys package <appId> | grep lastUpdateTime`.
4. **Syntax:** `maestro check-syntax` every flow and subflow you changed.

## What a run changes, and must restore

| Setting | During the run | Read it before | Restore |
|---|---|---|---|
| Theme | `cmd uimode night yes/no` | `cmd uimode night` | the saved mode |
| Font scale | `settings put system font_scale <f>` | `settings get system font_scale` | the saved value |
| Animations | the three `*_animation_scale` / `animator_duration_scale` keys to 0 | `settings get global <key>` | the saved values |
| Stay awake | `stay_on_while_plugged_in` 7 | `settings get global stay_on_while_plugged_in` | the saved value |
| Do Not Disturb | `cmd notification set_dnd on` (hides heads-up notifications) | `settings get global zen_mode` | `set_dnd` off / priority / on / alarms for 0 / 1 / 2 / 3 |
| Autofill and credential providers, if sign-in sheets cover fields | off | `settings get secure autofill_service` (and `credential_service`) | the saved values |

- A saved `null` means the key was unset: restore it with `settings delete`, not by writing a value.
- Never write `zen_mode` with `settings put`; use `cmd notification set_dnd`.
- Before each flow, wake the screen, dismiss a swipe lock (`wm dismiss-keyguard`) and collapse the notification shade (`cmd statusbar collapse`).

## Running

- Run the whole set, every flow × theme × font, in the background with output in a scratch log outside the repo. Don't do a single quick combination first and then the rest. Fill failed gaps afterwards into the same output folder.
- Maestro writes `takeScreenshot` files to its own output folder, not the working directory. Pass `--test-output-dir` per run and copy the PNGs into `<out>/<flow>/<theme>-<font>/`. Keep failure shots as `FAILED-<step>.png`, and empty a run's folder before rerunning it.
- Show progress as a grid, one row per theme-font and one column per flow (✅, ❌ with a short reason, ⏳ running, queued), with runs done out of total.
- To stop a run, kill the script and the maestro process, then check the device was restored.

## After a run

- **Check the device is restored:**
  ```sh
  adb -s <serial> shell cmd uimode night
  adb -s <serial> shell settings get system font_scale
  adb -s <serial> shell settings get global stay_on_while_plugged_in
  adb -s <serial> shell settings get global zen_mode
  adb -s <serial> shell settings list global | grep -E "animation_scale|animator"
  ```
  Compare each with the value saved before the run, and say so in your report.
- **Diagnose a failure:** grep the run's log for `Assertion is false|not found|No visible`, look at the `FAILED-*.png` to see what was really on screen, and use `maestro hierarchy` (summarised, not read in full) when an element is visible but not found.
- **Look at every shot before sharing.** Reshoot any frame with a notification, a real person's data or a password field showing.

## Contact sheets for the PR

- One image per flow: steps as columns (from the `NN-step-name` screenshot names), theme × font as rows (light 1.0, dark 1.0, light 2.0, dark 2.0), the flow and device in the title, under 2 MB. Build them with the project's script; if there is none, write one that reads the run folder (don't hand-assemble images).
- Put them in the PR under a screenshots heading, one bold heading per flow, with a `<!-- drag <file> here -->` placeholder for each. `gh` can't upload images, so open the folder for the user to drag them in.
- In the phase walkthrough's **Evidence**, add a flow × theme table: one row per flow, one column per theme-font, each cell ✅ or ❌, and the contact sheet's path for each flow.
