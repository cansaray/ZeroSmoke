#!/bin/bash

# UI Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo "🚀 Running optimized pre-commit checks..."

# 1. Auto-Fixer
echo -n "🎨 Formatting changed files... "
CHANGED_FILES=$(git diff --cached --name-only | grep "\.dart$")
if [ -n "$CHANGED_FILES" ]; then
  flutter format $CHANGED_FILES > /dev/null 2>&1
  git add $CHANGED_FILES
  echo -e "${GREEN}Done${NC}"
else
  echo "Skipped (no changes)"
fi

# 2. Security & License Scan (Only on lockfile change)
./scripts/security-scan.sh
if [ $? -ne 0 ]; then
  exit 1
fi

./scripts/license-check.sh
if [ $? -ne 0 ]; then
  exit 1
fi

# 3. Parallel Analysis & Tests
echo "⚡ Starting Analyze and Tests (Parallel)..."

(flutter analyze > analyze_out.log 2>&1) &
ANALYZE_PID=$!

(flutter test --coverage > test_out.log 2>&1) &
TEST_PID=$!

wait $ANALYZE_PID
ANALYZE_EXIT=$?
wait $TEST_PID
TEST_EXIT=$?

# Dynamic Logging: Show only on failure
if [ $ANALYZE_EXIT -ne 0 ]; then
  echo -e "${RED}❌ Analyze Failed:${NC}"
  cat analyze_out.log
  rm analyze_out.log test_out.log
  exit 1
else
  echo -e "${GREEN}✅ Analyze Passed${NC}"
fi

if [ $TEST_EXIT -ne 0 ]; then
  echo -e "${RED}❌ Tests Failed:${NC}"
  cat test_out.log
  rm analyze_out.log test_out.log
  exit 1
else
  echo -e "${GREEN}✅ Tests Passed${NC}"
fi

rm -f analyze_out.log test_out.log
exit 0
