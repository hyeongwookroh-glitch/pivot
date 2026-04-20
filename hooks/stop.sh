#!/bin/bash
# Stop hook — mark session end in today's notes

PIVOT_MEMORY="${PIVOT_MEMORY_DIR:-$HOME/Documents/Pivot_Memory}"
SESSION_DIR="$PIVOT_MEMORY/session_notes/pivot"
TODAY=$(date +%Y-%m-%d)
SESSION_FILE="$SESSION_DIR/$TODAY.md"

if [ -f "$SESSION_FILE" ]; then
  echo "" >> "$SESSION_FILE"
  echo "---" >> "$SESSION_FILE"
  echo "_Session ended: $(date '+%H:%M')_" >> "$SESSION_FILE"
fi
