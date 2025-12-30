#!/usr/bin/env bash

# Final MVP Polish and Release Preparation Script
# Performs final checks, optimizations, and prepares for release

set -e

echo "=================================================="
echo "Rebel Rebel - Final MVP Polish & Release Prep"
echo "=================================================="
echo ""

PROJECT_PATH="/Users/oleksandr.slynko/personal/rebelrebel"
GODOT_BIN="godot"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

echo "${BLUE}Phase 1: Code Quality Checks${NC}"
echo "--------------------------------------"

# Check for TODO comments
echo -n "Checking for unresolved TODOs... "
TODO_COUNT=$(grep -r "TODO\|FIXME\|XXX\|HACK" scripts/ tests/ --include="*.gd" 2>/dev/null | wc -l | tr -d ' ')
if [ "$TODO_COUNT" -gt 0 ]; then
	echo -e "${YELLOW}WARNING: Found $TODO_COUNT TODO comments${NC}"
	WARNINGS=$((WARNINGS + 1))
else
	echo -e "${GREEN}OK${NC}"
fi

# Check for debug print statements
echo -n "Checking for debug print statements... "
DEBUG_PRINTS=$(grep -r "print(" scripts/ --include="*.gd" | grep -v "print_" | grep -v "#.*print(" | wc -l | tr -d ' ')
if [ "$DEBUG_PRINTS" -gt 50 ]; then
	echo -e "${YELLOW}WARNING: Found $DEBUG_PRINTS print statements (consider logging system)${NC}"
	WARNINGS=$((WARNINGS + 1))
else
	echo -e "${GREEN}OK (found $DEBUG_PRINTS)${NC}"
fi

# Check for hardcoded paths
echo -n "Checking for hardcoded paths... "
HARDCODED=$(grep -r '"/Users/\|C:\\' scripts/ tests/ --include="*.gd" 2>/dev/null | grep -v "^#" | wc -l | tr -d ' ')
if [ "$HARDCODED" -gt 0 ]; then
	echo -e "${RED}ERROR: Found $HARDCODED hardcoded paths${NC}"
	echo "Run: grep -r '/Users/\\|C:\\\\' scripts/ tests/ --include='*.gd'"
	ERRORS=$((ERRORS + 1))
else
	echo -e "${GREEN}OK${NC}"
fi

echo ""
echo "${BLUE}Phase 2: Performance Checks${NC}"
echo "--------------------------------------"

# Count total scripts and estimate memory impact
SCRIPT_COUNT=$(find scripts/ -name "*.gd" | wc -l | tr -d ' ')
echo -e "${GREEN}Total scripts: $SCRIPT_COUNT${NC}"

# Count data files
DATA_COUNT=$(find data/ -name "*.json" 2>/dev/null | wc -l | tr -d ' ' || echo "0")
echo -e "${GREEN}Data files: $DATA_COUNT${NC}"

# Check scene count
SCENE_COUNT=$(find scenes/ -name "*.tscn" 2>/dev/null | wc -l | tr -d ' ' || echo "0")
echo -e "${GREEN}Scene files: $SCENE_COUNT${NC}"

echo ""
echo "${BLUE}Phase 3: Content Validation${NC}"
echo "--------------------------------------"

# Check for empty data files
echo -n "Checking for empty/missing data files... "
EMPTY_DATA=0
if ls data/*.json >/dev/null 2>&1; then
	for file in data/*.json; do
		if [ -f "$file" ]; then
			SIZE=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null)
			if [ "$SIZE" -lt 10 ]; then
				echo -e "${YELLOW}WARNING: $file is empty or very small${NC}"
				EMPTY_DATA=$((EMPTY_DATA + 1))
			fi
		fi
	done
fi

if [ "$EMPTY_DATA" -eq 0 ]; then
	echo -e "${GREEN}OK${NC}"
else
	echo -e "${YELLOW}$EMPTY_DATA empty/small data files found${NC}"
	WARNINGS=$((WARNINGS + 1))
fi

# Validate JSON files
echo -n "Validating JSON syntax... "
JSON_ERRORS=0
if ls data/*.json >/dev/null 2>&1; then
	for file in data/*.json; do
		if [ -f "$file" ]; then
			if ! python3 -m json.tool "$file" > /dev/null 2>&1; then
				echo -e "${RED}ERROR: Invalid JSON in $file${NC}"
				JSON_ERRORS=$((JSON_ERRORS + 1))
			fi
		fi
	done
fi

if [ "$JSON_ERRORS" -eq 0 ]; then
	echo -e "${GREEN}OK${NC}"
else
	echo -e "${RED}$JSON_ERRORS JSON files have errors${NC}"
	ERRORS=$((ERRORS + 1))
fi

echo ""
echo "${BLUE}Phase 4: Build System${NC}"
echo "--------------------------------------"

# Run main build script
echo "Running build validation..."
if ./build.sh > /tmp/build_output.log 2>&1; then
	echo -e "${GREEN}✓ Build validation passed${NC}"
else
	echo -e "${RED}✗ Build validation failed${NC}"
	tail -20 /tmp/build_output.log
	ERRORS=$((ERRORS + 1))
fi

echo ""
echo "${BLUE}Phase 5: Documentation${NC}"
echo "--------------------------------------"

# Check for required documentation files
REQUIRED_DOCS=("README.md" "RELEASE_CHECKLIST.md" "BUG_TRACKER.md" "PLAYTESTING_GUIDE.md")
for doc in "${REQUIRED_DOCS[@]}"; do
	echo -n "Checking $doc... "
	if [ -f "$doc" ]; then
		SIZE=$(stat -f%z "$doc" 2>/dev/null || stat -c%s "$doc" 2>/dev/null)
		if [ "$SIZE" -gt 100 ]; then
			echo -e "${GREEN}OK ($SIZE bytes)${NC}"
		else
			echo -e "${YELLOW}WARNING: File is very small${NC}"
			WARNINGS=$((WARNINGS + 1))
		fi
	else
		echo -e "${RED}MISSING${NC}"
		ERRORS=$((ERRORS + 1))
	fi
done

echo ""
echo "${BLUE}Phase 6: Version Control${NC}"
echo "--------------------------------------"

# Check git status
echo -n "Checking for uncommitted changes... "
if git diff --quiet && git diff --staged --quiet; then
	echo -e "${GREEN}OK (clean working directory)${NC}"
else
	echo -e "${YELLOW}WARNING: Uncommitted changes present${NC}"
	git status --short
	WARNINGS=$((WARNINGS + 1))
fi

# Check for version tag
echo -n "Checking for version tags... "
TAG_COUNT=$(git tag | wc -l | tr -d ' ')
if [ "$TAG_COUNT" -gt 0 ]; then
	LATEST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "none")
	echo -e "${GREEN}OK (latest: $LATEST_TAG)${NC}"
else
	echo -e "${YELLOW}WARNING: No version tags found${NC}"
	WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "${BLUE}Phase 7: Final Optimizations${NC}"
echo "--------------------------------------"

# Suggest optimizations
echo "Optimization suggestions:"

# Check script file sizes
LARGE_SCRIPTS=$(find scripts/ -name "*.gd" -size +50k | wc -l | tr -d ' ')
if [ "$LARGE_SCRIPTS" -gt 0 ]; then
	echo -e "  ${YELLOW}• Consider splitting $LARGE_SCRIPTS large scripts (>50KB)${NC}"
fi

# Check for duplicate code patterns (simplified check)
echo "  • Consider running a code duplication detector for further optimization"

# Memory optimization
echo "  • Review ResourceManager pooling for frequently created objects"
echo "  • Consider lazy loading for data files"

echo ""
echo "${BLUE}Phase 8: Polish Checklist${NC}"
echo "--------------------------------------"

echo "Manual polish tasks to verify:"
echo "  [ ] All UI transitions smooth and polished"
echo "  [ ] Sound effects play at appropriate volumes"
echo "  [ ] Tutorial is clear and helpful"
echo "  [ ] All victory paths are achievable"
echo "  [ ] Game difficulty feels balanced"
echo "  [ ] No placeholder text or graphics"
echo "  [ ] Loading screens informative"
echo "  [ ] Error messages user-friendly"
echo "  [ ] Keyboard shortcuts work as expected"
echo "  [ ] Mouse tooltips are accurate"

echo ""
echo "=================================================="
echo "                  SUMMARY"
echo "=================================================="
echo ""

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
	echo -e "${GREEN}✓ ALL CHECKS PASSED - READY FOR RELEASE!${NC}"
	echo ""
	echo "Next steps:"
	echo "  1. Run ./build_release.sh to create release builds"
	echo "  2. Test builds on target platforms"
	echo "  3. Create distribution packages"
	echo "  4. Update marketing materials"
	echo "  5. Prepare release announcement"
	exit 0
elif [ $ERRORS -eq 0 ]; then
	echo -e "${YELLOW}✓ CHECKS PASSED WITH WARNINGS${NC}"
	echo -e "${YELLOW}Warnings: $WARNINGS${NC}"
	echo ""
	echo "Review warnings before release, but build can proceed."
	exit 0
else
	echo -e "${RED}✗ CHECKS FAILED${NC}"
	echo -e "${RED}Errors: $ERRORS${NC}"
	echo -e "${YELLOW}Warnings: $WARNINGS${NC}"
	echo ""
	echo "Fix errors before proceeding with release."
	exit 1
fi
