#!/usr/bin/env bash
# Claude Swarm — Status Line Script
# Shows swarm progress in the Claude Code status bar
# Used by the statusLine config in settings.json
#
# Output format: [Swarm: 3/6 tasks | 4 agents] or empty if no swarm running

set -euo pipefail

# Check if a swarm team exists
TEAM_CONFIG=$(ls ~/.claude/teams/*/config.json 2>/dev/null | head -1)

if [ -z "$TEAM_CONFIG" ]; then
  # No active swarm — output nothing
  exit 0
fi

# Get team name
TEAM_NAME=$(basename "$(dirname "$TEAM_CONFIG")")

# Count active agent processes
ACTIVE_AGENTS=$(ps aux | grep -- "--team-name $TEAM_NAME" | grep -v grep | wc -l | tr -d ' ')

# Count tasks by status from task files
TASK_DIR="$HOME/.claude/tasks/$TEAM_NAME"
if [ -d "$TASK_DIR" ]; then
  TOTAL=$(find "$TASK_DIR" -name "*.json" -type f 2>/dev/null | wc -l | tr -d ' ')
  COMPLETED=$(grep -rl '"status":"completed"' "$TASK_DIR" 2>/dev/null | wc -l | tr -d ' ')
  IN_PROGRESS=$(grep -rl '"status":"in_progress"' "$TASK_DIR" 2>/dev/null | wc -l | tr -d ' ')
else
  TOTAL=0
  COMPLETED=0
  IN_PROGRESS=0
fi

# Only show if there's an active swarm
if [ "$ACTIVE_AGENTS" -gt 0 ] || [ "$IN_PROGRESS" -gt 0 ]; then
  echo "[Swarm: ${COMPLETED}/${TOTAL} tasks | ${ACTIVE_AGENTS} agents active]"
elif [ "$TOTAL" -gt 0 ] && [ "$COMPLETED" -eq "$TOTAL" ]; then
  echo "[Swarm: ✅ ${TEAM_NAME} complete]"
fi
