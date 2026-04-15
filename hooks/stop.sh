#!/bin/bash
# Stop hook — mark session end in today's notes

PATRASCHE_MEMORY="${PATRASCHE_MEMORY_DIR:-$HOME/Documents/Patrasche_Memory}"
SESSION_DIR="$PATRASCHE_MEMORY/session_notes/patrasche"
TODAY=$(date +%Y-%m-%d)
SESSION_FILE="$SESSION_DIR/$TODAY.md"

if [ -f "$SESSION_FILE" ]; then
  echo "" >> "$SESSION_FILE"
  echo "---" >> "$SESSION_FILE"
  echo "_Session ended: $(date '+%H:%M')_" >> "$SESSION_FILE"
fi
