#!/bin/bash
# Truth Lens AI — Ralph Loop
# Runs Claude Code in autonomous iterations, one task per cycle.
# State persists via files (IMPLEMENTATION_PLAN.md checkboxes, AGENTS.md memory).

set -euo pipefail

MAX_ITERATIONS=50
SLEEP_BETWEEN=2
LOG_DIR=".ralph-logs"
PROMPT_FILE="PROMPT_build.md"
PLAN_FILE="IMPLEMENTATION_PLAN.md"

# Create log directory
mkdir -p "$LOG_DIR"

# Count remaining tasks
count_remaining() {
    grep -c '^\- \[ \]' "$PLAN_FILE" 2>/dev/null || echo "0"
}

echo "=========================================="
echo "  Truth Lens AI — Ralph Loop"
echo "=========================================="
echo "Prompt: $PROMPT_FILE"
echo "Plan:   $PLAN_FILE"
echo "Logs:   $LOG_DIR/"
echo ""

for i in $(seq 1 $MAX_ITERATIONS); do
    REMAINING=$(count_remaining)
    TIMESTAMP=$(date '+%Y%m%d-%H%M%S')
    LOG_FILE="$LOG_DIR/iteration-${i}-${TIMESTAMP}.log"

    echo "------------------------------------------"
    echo "Iteration $i | Tasks remaining: $REMAINING | $(date '+%H:%M:%S')"
    echo "------------------------------------------"

    # Exit if no tasks remain
    if [ "$REMAINING" -eq 0 ]; then
        echo "All tasks completed! Exiting loop."
        break
    fi

    # Run Claude Code with the build prompt
    cat "$PROMPT_FILE" | claude --print --dangerously-skip-permissions --verbose 2>&1 | tee "$LOG_FILE"
    EXIT_CODE=${PIPESTATUS[1]:-0}

    echo ""
    echo "Iteration $i finished with exit code $EXIT_CODE"
    echo "Log: $LOG_FILE"

    # Check if tasks were completed
    NEW_REMAINING=$(count_remaining)
    if [ "$NEW_REMAINING" -eq "$REMAINING" ]; then
        echo "WARNING: No task was completed in this iteration."
        echo "Check the log for errors: $LOG_FILE"
    else
        COMPLETED=$((REMAINING - NEW_REMAINING))
        echo "Completed $COMPLETED task(s). $NEW_REMAINING remaining."

        # Push to remote (track progress)
        echo "Pushing to remote..."
        if git push 2>&1; then
            echo "✓ Changes pushed to remote"
        else
            echo "⚠️  Push failed (continuing anyway)"
        fi
    fi

    echo ""

    # Sleep between iterations
    sleep $SLEEP_BETWEEN
done

FINAL_REMAINING=$(count_remaining)
echo "=========================================="
echo "  Loop finished."
echo "  Total iterations: $i"
echo "  Tasks remaining: $FINAL_REMAINING"
echo "=========================================="
