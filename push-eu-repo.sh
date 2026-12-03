#!/usr/bin/env bash
# Run in Terminal.app (outside Cursor). Pushes this tree to Mergordin/lora-scan-eu.
set -euo pipefail
cd "$(dirname "$0")"

REPO_URL="https://github.com/Mergordin/lora-scan-eu.git"

if ! command -v gh >/dev/null; then
  echo "Installing GitHub CLI…"
  brew install gh
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Log in to GitHub (a browser window opens)…"
  gh auth login --hostname github.com --git-protocol https --web
fi

LOGIN=$(gh api user --jq .login)
echo "Logged in as: $LOGIN"

if git remote get-url eu >/dev/null 2>&1; then
  git remote set-url eu "$REPO_URL"
else
  git remote add eu "$REPO_URL"
fi

echo "Pushing main → $REPO_URL"
git push -u eu main
echo
echo "Done: https://github.com/Mergordin/lora-scan-eu"
open "https://github.com/Mergordin/lora-scan-eu"
