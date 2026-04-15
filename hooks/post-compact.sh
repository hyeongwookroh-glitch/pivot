#!/bin/bash
# PostCompact hook — re-inject critical context after context compaction

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PATRASCHE_MEMORY="${PATRASCHE_MEMORY_DIR:-$HOME/Documents/Patrasche_Memory}"
SESSION_DIR="$PATRASCHE_MEMORY/session_notes/patrasche"
MEMORY_DIR="$REPO_ROOT/.claude/memory"

echo "=== [Patrasche PostCompact Recovery] ==="
echo ""

echo "## Core Persona"
echo ""
cat "$REPO_ROOT/CLAUDE.md"
echo ""

for cp in "$PATRASCHE_MEMORY/checkpoint.md" "$MEMORY_DIR/checkpoint.md"; do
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
