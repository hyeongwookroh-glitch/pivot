#!/bin/bash
# SessionStart hook — load previous session context before first response

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CADENCE_MEMORY="${CADENCE_MEMORY_DIR:-$HOME/Documents/CADENCE_Memory}"
SESSION_DIR="$CADENCE_MEMORY/session_notes/cadence"
TEAM_MEMORY_DIR="$REPO_ROOT/.claude/memory"

echo "=== [CADENCE Session Startup] ==="
echo ""

# 0. LogCompact — archive old session notes before loading
COMPACT_OUT=$(bash "$REPO_ROOT/hooks/log-compact.sh" 2>&1)
echo "$COMPACT_OUT"
echo ""

# 1. Main session notes — most recent first, check Pending
echo "## Session Notes"
echo ""
HAS_PENDING=false
for f in $(ls -t "$SESSION_DIR"/*.md 2>/dev/null | head -3); do
  [ -f "$f" ] || continue
  BASENAME=$(basename "$f")
  if grep -q "### Pending" "$f" 2>/dev/null; then
    echo "### $BASENAME — ⚠ HAS PENDING"
    # Show last Pending section (the final one in the file is most current)
    tail -r "$f" | awk '/^---$/{if(found) exit} /^### Pending/{found=1} found{print}' | tail -r | tail -20
    echo ""
    HAS_PENDING=true
  else
    echo "### $BASENAME — no pending items"
  fi
done

if [ "$HAS_PENDING" = true ]; then
  echo "⚠ Pending items found above. Address before new work."
  echo ""
fi

# 2. Team member session notes (summaries)
echo "## Team Session Notes"
echo ""
for f in "$TEAM_MEMORY_DIR"/session_*.md; do
  [ -f "$f" ] || continue
  echo "### $(basename "$f")"
  cat "$f"
  echo ""
done

# 3. Checkpoint
for cp in "$CADENCE_MEMORY/checkpoint.md" "$TEAM_MEMORY_DIR/checkpoint.md"; do
  if [ -f "$cp" ]; then
    echo "## Last Checkpoint"
    echo ""
    cat "$cp"
    echo ""
    break
  fi
done

# 4. Memory index
if [ -f "$TEAM_MEMORY_DIR/MEMORY.md" ]; then
  echo "## Memory Index"
  echo ""
  cat "$TEAM_MEMORY_DIR/MEMORY.md"
  echo ""
fi

echo "=== [Session Startup Complete] ==="
