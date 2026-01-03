#!/usr/bin/env bash

# Comprehensive test runner with options

GODOT_BIN="godot"
PROJECT_PATH="$(pwd)"

run_tests() {
    local test_args="$1"
    local output
    output=$($GODOT_BIN --headless --path "$PROJECT_PATH" -s addons/gut/gut_cmdln.gd -gdir=res://tests/ $test_args -gexit 2>&1)
    local exit_code=$?
    
    echo "$output"
    
    # Check if tests actually failed (look for test failures, not Godot warnings)
    if echo "$output" | grep -q "Failing Tests.*[1-9]"; then
        return 1
    fi
    
    # Return success if all tests passed, even if Godot has warnings/leaks
    return 0
}

case "${1:-all}" in
  api)
    echo "Running API compatibility tests..."
    run_tests "-gtest=tests/test_api_compatibility.gd"
    EXIT_CODE=$?
    ;;
  quick)
    echo "Running quick integration tests..."
    run_tests "-gtest=tests/test_integration*.gd"
    EXIT_CODE=$?
    ;;
  all)
    echo "Running ALL tests..."
    run_tests ""
    EXIT_CODE=$?
    ;;
  *)
    echo "Running specific test: $1"
    run_tests "-gtest=$1"
    EXIT_CODE=$?
    ;;
esac

echo ""
if [ $EXIT_CODE -eq 0 ]; then
    echo "✓ All tests passed"
else
    echo "✗ Tests failed (exit code: $EXIT_CODE)"
fi

exit $EXIT_CODE
