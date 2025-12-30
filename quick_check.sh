#!/usr/bin/env bash

set -e

PROJECT_PATH="/Users/oleksandr.slynko/personal/rebelrebel"
GODOT_BIN="godot"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

VALIDATION_FAILED=0

echo "Quick Check - Modified Files Only"
echo "=================================="

# Get modified files (staged + unstaged)
MODIFIED_GD_FILES=$(git diff --name-only HEAD --diff-filter=ACMR | grep '\.gd$' || true)

if [ -z "$MODIFIED_GD_FILES" ]; then
    echo -e "${YELLOW}No modified .gd files found${NC}"
    echo "Checking last commit instead..."
    MODIFIED_GD_FILES=$(git diff --name-only HEAD~1 HEAD | grep '\.gd$' || true)
fi

if [ -z "$MODIFIED_GD_FILES" ]; then
    echo -e "${GREEN}✓ No GDScript files to check${NC}"
    exit 0
fi

echo "Checking modified files:"
echo "$MODIFIED_GD_FILES"
echo ""

for script in $MODIFIED_GD_FILES; do
    if [ -f "$script" ]; then
        echo -n "Validating $script... "
        ERROR_OUTPUT=$($GODOT_BIN --headless --check-only --script "$script" 2>&1)
        if echo "$ERROR_OUTPUT" | grep -q "ERROR\|Parse Error"; then
            echo -e "${RED}FAILED${NC}"
            echo "$ERROR_OUTPUT"
            VALIDATION_FAILED=1
        else
            echo -e "${GREEN}OK${NC}"
        fi
    fi
done

echo ""
echo "=================================="
if [ $VALIDATION_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All modified files validated${NC}"
    exit 0
else
    echo -e "${RED}✗ Validation failed${NC}"
    exit 1
fi
