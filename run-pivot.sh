#!/bin/bash
cd "$(dirname "$0")"

while true; do
  claude \
    --model opus \
    --effort max \
    --dangerously-skip-permissions \
    --strict-mcp-config --mcp-config .mcp-pivot.json \
    --dangerously-load-development-channels server:pivot
  EXIT_CODE=$?
  echo "[$(date)] Pivot exited (code: $EXIT_CODE), restarting in 3s..."
  sleep 3
done
