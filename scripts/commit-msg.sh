#!/bin/bash

# Conventional Commits regex
COMMIT_MSG_REGEX="^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert|merge)(\(.+\))?!?: .+"

COMMIT_MSG_FILE=$1
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

if [[ ! $COMMIT_MSG =~ $COMMIT_MSG_REGEX ]]; then
  echo "❌ Invalid commit message format."
  echo "Standard: <type>(<scope>): <description>"
  echo "Example: feat(auth): add google login"
  exit 1
fi

echo "✅ Commit message format is valid."
exit 0
