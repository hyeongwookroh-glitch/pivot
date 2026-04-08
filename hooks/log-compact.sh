#!/bin/bash
# LogCompact — archive session notes older than 3 days into monthly journals
# Called by session-start.sh or manually
CADENCE_MEMORY="${CADENCE_MEMORY_DIR:-$HOME/Documents/CADENCE_Memory}"
SESSION_DIR="$CADENCE_MEMORY/session_notes/cadence"
JOURNAL_DIR="$CADENCE_MEMORY/journals"

# macOS date: -v flag; Linux: -d flag
CUTOFF=$(date -v-3d +%Y-%m-%d 2>/dev/null || date -d '3 days ago' +%Y-%m-%d)

mkdir -p "$JOURNAL_DIR"

ARCHIVED=0
for f in "$SESSION_DIR"/*.md; do
  [ -f "$f" ] || continue
  BASENAME=$(basename "$f" .md)

  # Only process date-formatted filenames (YYYY-MM-DD)
  echo "$BASENAME" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' || continue

  # Skip recent files (within 3 days)
  [ "$BASENAME" \> "$CUTOFF" ] && continue
  [ "$BASENAME" = "$CUTOFF" ] && continue

  # Group into monthly journal
  MONTH=$(echo "$BASENAME" | cut -d- -f1-2)
  JOURNAL="$JOURNAL_DIR/$MONTH.md"

  # Create journal header if new
  if [ ! -f "$JOURNAL" ]; then
    echo "# CADENCE Journal — $MONTH" > "$JOURNAL"
  fi

  # Append condensed entry: Done section + first 5 lines of Pending
  {
    echo ""
    echo "---"
    echo "## $BASENAME"
    echo ""
    # Extract Done section
    awk '/^### Done/,/^### [^D]/' "$f" | head -30
    # Extract final Pending section (brief)
    echo ""
    echo "### Pending (at session end)"
    tail -r "$f" 2>/dev/null | awk '/^### Pending/{found=1} found{print}' | tail -r | head -10
  } >> "$JOURNAL"

  # Remove original
  rm "$f"
  ARCHIVED=$((ARCHIVED + 1))
done

if [ $ARCHIVED -gt 0 ]; then
  echo "LogCompact: archived $ARCHIVED session note(s) to $JOURNAL_DIR/"
else
  echo "LogCompact: nothing to archive (all notes within 3-day window)"
fi
