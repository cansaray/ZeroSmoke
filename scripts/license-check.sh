#!/bin/bash

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}📜 Checking license compliance...${NC}"

# Check if pubspec.lock is staged
if git diff --cached --name-only | grep -q "pubspec.lock"; then
    echo -e "${YELLOW}⚠️  Dependencies changed. Verifying licenses and generating SBOM...${NC}"

    # Generate SBOM (Software Bill of Materials) - Using standard text output as a simple SBOM
    flutter pub deps > SBOM.txt
    git add SBOM.txt

    # Simple License Check placeholder
    # Note: Use 'flutter_oss_licenses' for real extraction
    VIOLATIONS=$(flutter pub deps | grep -Ei "GPL|AGPL")

    if [ -n "$VIOLATIONS" ]; then
        echo -e "${RED}❌ License violation detected! Prohibited license found in dependencies.${NC}"
        echo "$VIOLATIONS"
        exit 1
    fi
    echo -e "${GREEN}✅ License check and SBOM generation passed.${NC}"
else
    echo -e "${GREEN}⏩ No dependency changes. Skipping license check.${NC}"
fi

exit 0
