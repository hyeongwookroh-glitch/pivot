#!/bin/bash
# Stop hook — mark session end in today's notes
CADENCE_MEMORY="${CADENCE_MEMORY_DIR:-$HOME/Documents/CADENCE_Memory}"
SESSION_DIR="$CADENCE_MEMORY/session_notes/cadence"
TODAY=$(date +%Y-%m-%d)
SESSION_FILE="$SESSION_DIR/$TODAY.md"

if [ -f "$SESSION_FILE" ]; then
  echo "" >> "$SESSION_FILE"
  echo "---" >> "$SESSION_FILE"
  echo "_Session ended: $(date '+%H:%M KST')_" >> "$SESSION_FILE"
fi
