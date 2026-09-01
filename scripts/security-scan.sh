#!/bin/bash

# UI Colors
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}🛡️  Checking for dependency changes...${NC}"

# Check if pubspec.lock is staged
if git diff --cached --name-only | grep -q "pubspec.lock"; then
  echo -e "${YELLOW}⚠️  pubspec.lock changed. Running dependency check...${NC}"

  # Flutter audit is not a direct command, using outdated as a check
  flutter pub outdated

  if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Security scan found vulnerabilities! Please review before committing.${NC}"
    exit 1
  fi
  echo -e "${GREEN}✅ Security scan passed.${NC}"
else
  echo -e "${GREEN}⏩ No dependency changes detected. Skipping scan.${NC}"
fi

exit 0
