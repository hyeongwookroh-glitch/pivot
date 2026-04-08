#!/bin/bash
# PreCompact hook — force checkpoint write before context compression
CADENCE_MEMORY="${CADENCE_MEMORY_DIR:-$HOME/Documents/CADENCE_Memory}"
CHECKPOINT="$CADENCE_MEMORY/checkpoint.md"

echo "=== [CADENCE PreCompact] ==="
echo ""
echo "⚠ Context compaction imminent."
echo ""

# If checkpoint already exists, show it for reference
if [ -f "$CHECKPOINT" ]; then
  echo "## Previous Checkpoint (stale — overwrite)"
  cat "$CHECKPOINT"
  echo ""
fi

echo "MANDATORY: Write checkpoint BEFORE any other response."
echo "Path: $CHECKPOINT"
echo ""
echo "Format:"
echo '```'
echo "# Checkpoint — $(date '+%Y-%m-%d %H:%M KST')"
echo "## Active Task"
echo "{what you are currently doing}"
echo "## Working State"
echo "{key decisions made, files modified, blockers}"
echo "## Next Step"
echo "{immediate next action after recovery}"
echo '```'
echo ""
echo "Also ensure today's session notes have up-to-date ### Pending section."
echo ""
echo "=== [Write checkpoint FIRST, then continue] ==="
