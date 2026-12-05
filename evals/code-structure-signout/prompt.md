---
runs: 3
max_turns: 35
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Write, Edit]
---

This repo's file-specific rules are in `.claude/rules/` (they would normally load automatically); read them first and follow them.

Add sign out. `AuthRepository` gets a sign-out function, implemented in `AuthRepositoryImpl` with `SessionStore.clear()`. Then add a Profile screen in `feature/profile` with the user's name and a "Sign out" button; after a successful sign out it calls an `onSignedOut` callback so navigation can go back to the welcome screen. Write the files; you don't need to build or wire navigation.
