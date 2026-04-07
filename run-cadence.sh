#!/bin/bash
# CADENCE — Claude Code session start script (auto-restart wrapper)
cd "$(dirname "$0")"
export MAGI_AGENT=cadence

notify_exit() {
  source .env 2>/dev/null
  local TOKEN="$SLACK_BOT_TOKEN"
  local CHANNEL="$SLACK_CADENCE_HOME_CHANNEL"
  local CODE=$1
  if [ -n "$TOKEN" ] && [ -n "$CHANNEL" ]; then
    curl -s -X POST "https://slack.com/api/chat.postMessage" \
      -H "Authorization: Bearer ${TOKEN}" \
      -H "Content-Type: application/json" \
      -d "{\"channel\": \"${CHANNEL}\", \"text\": \"🎼 *[CADENCE]* Session ended (exit code: ${CODE}). Restarting in 3s...\"}" \
      > /dev/null 2>&1
  fi
}

while true; do
  claude \
    --model opus \
    --effort max \
    --dangerously-skip-permissions \
    --strict-mcp-config --mcp-config .mcp-cadence.json \
    --dangerously-load-development-channels server:cadence
  EXIT_CODE=$?
  echo "[$(date)] CADENCE exited (code: $EXIT_CODE), restarting in 3s..."
  notify_exit $EXIT_CODE
  sleep 3
done
