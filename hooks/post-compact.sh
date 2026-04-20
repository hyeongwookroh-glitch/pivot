#!/bin/bash
# PostCompact hook — re-inject critical context after context compaction

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PIVOT_MEMORY="${PIVOT_MEMORY_DIR:-$HOME/Documents/Pivot_Memory}"
SESSION_DIR="$PIVOT_MEMORY/session_notes/pivot"
MEMORY_DIR="$REPO_ROOT/.claude/memory"

echo "=== [Pivot PostCompact Recovery] ==="
echo ""

echo "## Core Persona"
echo ""
cat "$REPO_ROOT/CLAUDE.md"
echo ""

for cp in "$PIVOT_MEMORY/checkpoint.md" "$MEMORY_DIR/checkpoint.md"; do
  if [ -f "$cp" ]; then
    echo "## Checkpoint (recovered — act on this IMMEDIATELY)"
    echo ""
    cat "$cp"
    echo ""
    rm "$cp"
    break
  fi
done

TODAY=$(date +%Y-%m-%d)
if [ -f "$SESSION_DIR/$TODAY.md" ]; then
  echo "## Session Notes ($TODAY)"
  echo ""
  cat "$SESSION_DIR/$TODAY.md"
  echo ""
fi

if [ -f "$MEMORY_DIR/MEMORY.md" ]; then
  echo "## Memory Index"
  echo ""
  cat "$MEMORY_DIR/MEMORY.md"
  echo ""
fi

echo "=== [PostCompact Recovery Complete] ==="
