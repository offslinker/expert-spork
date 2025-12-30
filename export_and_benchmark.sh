#!/usr/bin/env bash

set -e

echo "================================================"
echo "Rebel Rebel - Export & Performance Benchmark"
echo "================================================"
echo ""

PROJECT_PATH="/Users/oleksandr.slynko/personal/rebelrebel"
GODOT_BIN="godot"
BUILD_DIR="$PROJECT_PATH/builds"
BENCHMARK_LOG="$BUILD_DIR/benchmark_results.txt"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Create builds directory
mkdir -p "$BUILD_DIR"

# Parse arguments
EXPORT_ONLY=0
BENCHMARK_ONLY=0
PRESET="macOS"

while [[ $# -gt 0 ]]; do
    case $1 in
        --export-only)
            EXPORT_ONLY=1
            shift
            ;;
        --benchmark-only)
            BENCHMARK_ONLY=1
            shift
            ;;
        --preset)
            PRESET="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--export-only] [--benchmark-only] [--preset <preset_name>]"
            exit 1
            ;;
    esac
done

# Step 1: Export the project
if [ $BENCHMARK_ONLY -eq 0 ]; then
    echo -e "${BLUE}Step 1: Exporting optimized binary...${NC}"
    echo "--------------------------------------"
    
    EXPORT_START=$(date +%s)
    
    case "$PRESET" in
        macOS)
            EXPORT_PATH="$BUILD_DIR/rebelrebel.app"
            ;;
        Linux)
            EXPORT_PATH="$BUILD_DIR/rebelrebel.x86_64"
            ;;
        Windows)
            EXPORT_PATH="$BUILD_DIR/rebelrebel.exe"
            ;;
        *)
            echo -e "${RED}Unknown preset: $PRESET${NC}"
            exit 1
            ;;
    esac
    
    # Remove old build
    if [ -e "$EXPORT_PATH" ]; then
        echo "Removing old build..."
        rm -rf "$EXPORT_PATH"
    fi
    
    # Export release build
    echo "Exporting '$PRESET' preset to: $EXPORT_PATH"
    if $GODOT_BIN --headless --path "$PROJECT_PATH" --export-release "$PRESET" "$EXPORT_PATH" 2>&1 | tee "$BUILD_DIR/export.log"; then
        EXPORT_END=$(date +%s)
        EXPORT_TIME=$((EXPORT_END - EXPORT_START))
        
        echo -e "${GREEN}✓ Export completed in ${EXPORT_TIME}s${NC}"
        
        # Get build size
        if [ -e "$EXPORT_PATH" ]; then
            BUILD_SIZE=$(du -sh "$EXPORT_PATH" | cut -f1)
            echo -e "${GREEN}✓ Build size: $BUILD_SIZE${NC}"
        fi
    else
        echo -e "${RED}✗ Export failed - check $BUILD_DIR/export.log${NC}"
        exit 1
    fi
    echo ""
fi

# Step 2: Performance Benchmarking
if [ $EXPORT_ONLY -eq 0 ]; then
    echo -e "${BLUE}Step 2: Running performance benchmarks...${NC}"
    echo "--------------------------------------"
    
    # Initialize benchmark log
    echo "================================================" > "$BENCHMARK_LOG"
    echo "Performance Benchmark - $(date)" >> "$BENCHMARK_LOG"
    echo "================================================" >> "$BENCHMARK_LOG"
    echo "" >> "$BENCHMARK_LOG"
    
    # Benchmark 1: Startup time
    echo -n "Measuring startup time... "
    STARTUP_TIMES=()
    for i in {1..5}; do
        START=$(date +%s.%N)
        
        case "$PRESET" in
            macOS)
                timeout 5s "$EXPORT_PATH/Contents/MacOS/rebelrebel" --headless --quit 2>/dev/null || true
                ;;
            Linux)
                timeout 5s "$EXPORT_PATH" --headless --quit 2>/dev/null || true
                ;;
            Windows)
                timeout 5s "$EXPORT_PATH" --headless --quit 2>/dev/null || true
                ;;
        esac
        
        END=$(date +%s.%N)
        DURATION=$(echo "$END - $START" | bc)
        STARTUP_TIMES+=($DURATION)
    done
    
    # Calculate average
    TOTAL=0
    for time in "${STARTUP_TIMES[@]}"; do
        TOTAL=$(echo "$TOTAL + $time" | bc)
    done
    AVG_STARTUP=$(echo "scale=3; $TOTAL / ${#STARTUP_TIMES[@]}" | bc)
    echo -e "${GREEN}${AVG_STARTUP}s (avg of 5 runs)${NC}"
    
    echo "Startup Time:" >> "$BENCHMARK_LOG"
    echo "  Average: ${AVG_STARTUP}s" >> "$BENCHMARK_LOG"
    echo "  Individual runs: ${STARTUP_TIMES[*]}" >> "$BENCHMARK_LOG"
    echo "" >> "$BENCHMARK_LOG"
    
    # Benchmark 2: Memory usage (macOS specific)
    if [ "$PRESET" = "macOS" ] && command -v /usr/bin/time &> /dev/null; then
        echo -n "Measuring memory usage... "
        
        case "$PRESET" in
            macOS)
                /usr/bin/time -l "$EXPORT_PATH/Contents/MacOS/rebelrebel" --headless --quit 2>&1 | grep -E "maximum resident set size" | tee -a "$BENCHMARK_LOG" || true
                ;;
        esac
        
        echo -e "${GREEN}Done${NC}"
    fi
    
    # Benchmark 3: Binary size analysis
    echo "" >> "$BENCHMARK_LOG"
    echo "Binary Size:" >> "$BENCHMARK_LOG"
    du -sh "$EXPORT_PATH" >> "$BENCHMARK_LOG"
    
    if [ "$PRESET" = "macOS" ]; then
        echo "" >> "$BENCHMARK_LOG"
        echo "macOS Bundle Contents:" >> "$BENCHMARK_LOG"
        du -sh "$EXPORT_PATH/Contents"/* >> "$BENCHMARK_LOG"
    fi
    
    echo ""
    echo -e "${GREEN}✓ Benchmark results saved to: $BENCHMARK_LOG${NC}"
    echo ""
    
    # Display summary
    echo -e "${BLUE}Performance Summary:${NC}"
    echo "--------------------------------------"
    cat "$BENCHMARK_LOG"
fi

echo ""
echo "================================================"
echo -e "${GREEN}✓ COMPLETE${NC}"
echo "================================================"
echo ""
echo "Build location: $EXPORT_PATH"
echo "Benchmark log:  $BENCHMARK_LOG"
echo ""
