#!/usr/bin/env bash

set -e

echo "================================================"
echo "Rebel Rebel - Build & Validation Script"
echo "================================================"
echo ""

PROJECT_PATH="/Users/oleksandr.slynko/personal/rebelrebel"
GODOT_BIN="godot"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Track overall status
VALIDATION_FAILED=0

echo "Step 1: Validating GDScript files..."
echo "--------------------------------------"
SCRIPTS_FAILED=0
for script in scripts/*.gd tests/*.gd; do
    if [ -f "$script" ]; then
        echo -n "Checking $script... "
        if $GODOT_BIN --headless --check-only --script "$script" 2>&1 | grep -q "ERROR\|Parse Error"; then
            echo -e "${RED}FAILED${NC}"
            SCRIPTS_FAILED=1
            VALIDATION_FAILED=1
        else
            echo -e "${GREEN}OK${NC}"
        fi
    fi
done

if [ $SCRIPTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All scripts validated successfully${NC}"
else
    echo -e "${RED}✗ Some scripts have errors${NC}"
fi
echo ""

echo "Step 2: Importing and validating resources..."
echo "--------------------------------------"
if $GODOT_BIN --headless --path "$PROJECT_PATH" --import --quit 2>&1 | tee /tmp/godot_import.log | grep -q "ERROR"; then
    echo -e "${RED}✗ Resource import failed${NC}"
    cat /tmp/godot_import.log
    VALIDATION_FAILED=1
else
    echo -e "${GREEN}✓ All resources imported successfully${NC}"
fi
echo ""

# echo "Step 3: Running unit tests..."
# echo "--------------------------------------"
# if [ -d "$PROJECT_PATH/addons/gut" ]; then
#     echo "Running GUT tests..."
#     if $GODOT_BIN --headless --path "$PROJECT_PATH" -d -s addons/gut/gut_cmdln.gd 2>&1 | tee /tmp/godot_tests.log; then
#         echo -e "${GREEN}✓ Tests completed${NC}"
#     else
#         echo -e "${YELLOW}⚠ GUT tests may have issues (check output above)${NC}"
#     fi
# else
#     echo -e "${YELLOW}⚠ GUT addon not found - skipping unit tests${NC}"
#     echo "Install GUT from: https://github.com/bitwes/Gut"
# fi
# echo ""

echo "================================================"
if [ $VALIDATION_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ BUILD SUCCESSFUL - All validations passed${NC}"
    echo "================================================"
    exit 0
else
    echo -e "${RED}✗ BUILD FAILED - Validation errors found${NC}"
    echo "================================================"
    exit 1
fi
