#!/bin/bash
# Usage: git-shim.sh — make a working `git` available inside eval runs.
# /usr/bin/git is an xcrun shim that writes a cache under /var/folders, which the eval sandbox denies.
# Copy the real binary into the run's temp HOME and put it first on PATH via the shell rc files.
set -euo pipefail
real=""
for c in /Library/Developer/CommandLineTools/usr/bin/git /Applications/Xcode.app/Contents/Developer/usr/bin/git /opt/homebrew/bin/git; do
  [ -x "$c" ] && { real="$c"; break; }
done
[ -n "$real" ] || exit 0
mkdir -p "$HOME/.evalbin"
cp "$real" "$HOME/.evalbin/git"
for rc in .zshrc .bashrc .zprofile .bash_profile; do
  printf 'export PATH="$HOME/.evalbin:$PATH"\nexport GIT_EXEC_PATH="$HOME/.evalbin"\n' >> "$HOME/$rc"
done
