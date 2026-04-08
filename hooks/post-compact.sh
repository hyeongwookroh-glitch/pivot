#!/bin/bash
# PostCompact hook — re-inject critical context after context compaction
# This is the most important hook: without it, compaction = amnesia

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CADENCE_MEMORY="${CADENCE_MEMORY_DIR:-$HOME/Documents/CADENCE_Memory}"
SESSION_DIR="$CADENCE_MEMORY/session_notes/cadence"
TEAM_MEMORY_DIR="$REPO_ROOT/.claude/memory"

echo "=== [CADENCE PostCompact Recovery] ==="
echo ""

# 1. Core persona
echo "## Core Persona"
echo ""
cat "$REPO_ROOT/CLAUDE.md"
echo ""

# 2. Checkpoint FIRST (working state = "지금 뭐 하고 있었지?" — 가장 급함)
for cp in "$CADENCE_MEMORY/checkpoint.md" "$TEAM_MEMORY_DIR/checkpoint.md"; do
  if [ -f "$cp" ]; then
    echo "## Checkpoint (recovered — act on this IMMEDIATELY)"
    echo ""
    cat "$cp"
    echo ""
    rm "$cp"
    break
  fi
done

# 3. Main session notes (today's date — history/context)
TODAY=$(date +%Y-%m-%d)
if [ -f "$SESSION_DIR/$TODAY.md" ]; then
  echo "## Session Notes ($TODAY)"
  echo ""
  cat "$SESSION_DIR/$TODAY.md"
  echo ""
fi

# 4. Team member session notes
echo "## Team Session Notes"
echo ""
for f in "$TEAM_MEMORY_DIR"/session_*.md; do
  [ -f "$f" ] || continue
  echo "### $(basename "$f")"
  cat "$f"
  echo ""
done

# 5. Memory index
if [ -f "$TEAM_MEMORY_DIR/MEMORY.md" ]; then
  echo "## Memory Index"
  echo ""
  cat "$TEAM_MEMORY_DIR/MEMORY.md"
  echo ""
fi

echo "=== [PostCompact Recovery Complete] ==="
