---
runs: 3
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Write, Edit]
---

This repo's file-specific rules are in `.claude/rules/` (they would normally load automatically); read them first and follow them.

Add a Trip history screen in `feature/trips`, built like the Wallet screen in `feature/wallet`: a top app bar titled "Trips", a scrolling list of past trips (pickup, drop-off, fare), and a "Book a ride" button pinned at the bottom. Define whatever UI state it needs. Write the files; you don't need to build or wire navigation.
