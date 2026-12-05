<!-- donatello:start -->
<!-- Managed by /donatello:onboard, which may replace everything up to donatello:end. Put project rules outside these markers. -->
## Spec workflow (Donatello plugin)
- Preferences: @docs/preferences.md (file-specific rules live in .claude/rules/)
- Models: plan and discuss in the main session; implement via donatello:implementer, review via donatello:reviewer, survey via donatello:scout
- Orientation: architecture in docs/architecture.md, requirements in docs/requirements.md (read when needed)
- Current work: .spec/ongoing/. Read the active phase's overview, spec, tasks, and the "Current state" section of walkthrough.md
- After each task: tick it in tasks.md and update the phase's walkthrough.md (create if missing). Maintainer sections first: Summary, Needs your decision (each with Suggested:), Deviations from spec, Test it yourself (numbered manual steps with expected results, covering everything visible so far), Evidence; then a --- divider and, for agents, Current state and Changes by task
- End of session: rewrite walkthrough.md "Current state"
- Rambles: on `ramble/*`, read only the frontmatter, Question and last 5 Log entries of that ramble's notes in `.spec/rambles/` (frontmatter `branch` matches); follow ramble mode; `/donatello:ramble` resumes
- Commands: /donatello:phase-new · /donatello:phase-discuss · /donatello:phase-run · /donatello:phase-review · /donatello:phase-archive · /donatello:ramble · /donatello:tour
<!-- donatello:end -->
