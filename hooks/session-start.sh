#!/bin/bash
# SessionStart hook — load previous session context before first response

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PATRASCHE_MEMORY="${PATRASCHE_MEMORY_DIR:-$HOME/Documents/Patrasche_Memory}"
SESSION_DIR="$PATRASCHE_MEMORY/session_notes/patrasche"
MEMORY_DIR="$REPO_ROOT/.claude/memory"

echo "=== [Patrasche Session Startup] ==="
echo ""

mkdir -p "$SESSION_DIR"

echo "## Session Notes"
echo ""
HAS_PENDING=false
for f in $(ls -t "$SESSION_DIR"/*.md 2>/dev/null | head -3); do
  [ -f "$f" ] || continue
  BASENAME=$(basename "$f")
  if grep -q "### Pending" "$f" 2>/dev/null; then
    echo "### $BASENAME — HAS PENDING"
    grep -A 20 "### Pending" "$f" | head -20
    echo ""
    HAS_PENDING=true
  else
    echo "### $BASENAME — no pending items"
  fi
done

if [ "$HAS_PENDING" = true ]; then
  echo "Pending items found above. Address before new work."
  echo ""
fi

if [ -f "$MEMORY_DIR/MEMORY.md" ]; then
  echo "## Memory Index"
  echo ""
  cat "$MEMORY_DIR/MEMORY.md"
  echo ""
fi

echo "=== [Session Startup Complete] ==="
