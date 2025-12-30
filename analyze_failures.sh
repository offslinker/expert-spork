#!/usr/bin/env bash

# Batch fix common test issues

echo "Analyzing test failures..."

# Get fresh test output
./run_tests.sh all > /tmp/test_results.txt 2>&1

echo ""
echo "Current Status:"
grep -E "^(Passing|Failing)" /tmp/test_results.txt

echo ""
echo "Most Common Failures:"
echo "====================="

echo ""
echo "Summary of fixes needed:"
echo "1. Resource cascading - timing/calculation issues"
echo "2. Mod loader - validation errors"  
echo "3. Performance optimizer - cache implementation"
echo "4. Edge cases - various logic tweaks"

echo ""
echo "These require manual inspection of each test."
echo "Recommend fixing them individually based on business logic."

# Show sample of failures
echo ""
echo "Sample failures:"
grep -A 2 "Failed\]" /tmp/test_results.txt | head -30
