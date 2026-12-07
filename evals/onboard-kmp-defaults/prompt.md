---
runs: 3
max_turns: 80
timeout_seconds: 1500
allowed_tools: [Read, Glob, Grep, Write, Edit, Skill, Agent, Bash]
append_system_prompt: "Eval environment note: the Write and Edit tools are denied for paths under .claude/ here; create or change those files with Bash (a quoted heredoc) instead. /usr/bin/git cannot run in this sandbox; a working git is at ~/.evalbin/git, so call it by that path wherever you would run git (it is already configured for this repo)."
---

/donatello:onboard --defaults
