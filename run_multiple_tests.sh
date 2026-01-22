#!/bin/bash

# Run multiple seeker automation test sets
# Alternates between Claude and Kode for 5 complete runs each

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOMATION_SCRIPT="$SCRIPT_DIR/run_seeker_automation.py"
DEPTH=5
NUM_RUNS=1

echo "=================================================="
echo "Multiple Seeker Automation Test Runner"
echo "=================================================="
echo "Depth: $DEPTH"
echo "Runs per agent: $NUM_RUNS"
echo "Total runs: $((NUM_RUNS * 2))"
echo "=================================================="
echo ""

if [ ! -f "$AUTOMATION_SCRIPT" ]; then
    echo "ERROR: Automation script not found at $AUTOMATION_SCRIPT"
    exit 1
fi

for run in $(seq 1 $NUM_RUNS); do
    echo ""
    echo "=================================================="
    echo "Run Set $run of $NUM_RUNS"
    echo "=================================================="
    echo ""

    echo "----------------------------------------------"
    echo "Running Claude Code - Depth $DEPTH (All Variations)"
    echo "Run $run of $NUM_RUNS"
    echo "----------------------------------------------"
    python3 "$AUTOMATION_SCRIPT" --depth $DEPTH --ai claude

    if [ $? -ne 0 ]; then
        echo "WARNING: Claude run $run failed with exit code $?"
    fi

    echo ""
    echo "Waiting 10 seconds before next run..."
    sleep 10

    echo ""
    echo "----------------------------------------------"
    echo "Running Kode - Depth $DEPTH (All Variations)"
    echo "Run $run of $NUM_RUNS"
    echo "----------------------------------------------"
    python3 "$AUTOMATION_SCRIPT" --depth $DEPTH --ai kode

    if [ $? -ne 0 ]; then
        echo "WARNING: Kode run $run failed with exit code $?"
    fi

    echo ""
    echo "Waiting 10 seconds before next run..."
    sleep 10

    echo ""
    echo "=================================================="
    echo "Completed Run Set $run of $NUM_RUNS"
    echo "=================================================="
    echo ""
done

echo ""
echo "=================================================="
echo "All Test Runs Complete!"
echo "=================================================="
echo "Total runs completed: $((NUM_RUNS * 2))"
echo "Results location: $SCRIPT_DIR/seeker_attempts/"
echo ""
echo "To analyze results, check the summary.json files in each run directory"
echo "=================================================="
