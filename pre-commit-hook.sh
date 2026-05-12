#!/bin/bash
# Pre-commit hook to prevent accidental commits of sensitive files
# Copy this to .git/hooks/pre-commit and make it executable (chmod +x)
# This helps prevent credentials from being committed

set -e

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🔍 Running pre-commit security checks...${NC}"

STAGED_FILES=$(git diff --cached --name-only)

# Check for sensitive files
SENSITIVE_FILES=('.env' 'secrets.json' 'config.json' 'local.properties' 'key.properties')

for SENSITIVE in "${SENSITIVE_FILES[@]}"; do
    if echo "$STAGED_FILES" | grep -q "$SENSITIVE"; then
        echo -e "${RED}❌ ERROR: Attempting to commit sensitive file: $SENSITIVE${NC}"
        echo "   Use 'git rm --cached $SENSITIVE' to remove from staging"
        exit 1
    fi
done

# Check for keystore files
if echo "$STAGED_FILES" | grep -qE '\.(jks|keystore|p12|pfx)$'; then
    echo -e "${RED}❌ ERROR: Attempting to commit a keystore file!${NC}"
    exit 1
fi

# Check for large binary files (> 10MB)
while read FILE; do
    if [[ -n "$FILE" ]]; then
        SIZE=$(git cat-file -s :0:"$FILE" 2>/dev/null || echo 0)
        if [[ $SIZE -gt 10485760 ]]; then
            echo -e "${YELLOW}⚠️  WARNING: Large file detected: $FILE ($(($SIZE / 1048576))MB)${NC}"
        fi
    fi
done < <(git diff --cached --name-only)

echo -e "${GREEN}✅ Security checks passed!${NC}"
exit 0
