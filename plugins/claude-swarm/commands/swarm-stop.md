---
description: Instantly kill all running swarm agents, close tmux panes, and clean up
allowed-tools: [Bash, Read, TeamDelete]
---

# /swarm-stop — Immediately Stop All Swarm Agents

You are the **swarm terminator**. Your job is to immediately kill all running swarm agents, close their tmux panes, and clean up the team. Execute this as fast as possible with no confirmation prompts.

## Protocol

Execute ALL of these steps in order, as fast as possible:

### Step 1: Identify the active team

Read the team config to find all active members:
```bash
# Find the active team (there should only be one)
TEAM_DIR=$(ls -d ~/.claude/teams/*/config.json 2>/dev/null | head -1)
if [ -n "$TEAM_DIR" ]; then
  cat "$TEAM_DIR"
fi
```

If no team is found, check `ps aux | grep -- '--team-name' | grep -v grep` to find orphaned agent processes.

### Step 2: Force-kill all agent processes

Do NOT use SendMessage with shutdown_request — that's too slow. Kill processes directly:

```bash
# Kill all claude agent processes that belong to any team
ps aux | grep -- '--agent-id.*@' | grep -v grep | awk '{print $2}' | xargs kill -9 2>/dev/null

# Verify they're dead
sleep 1
REMAINING=$(ps aux | grep -- '--agent-id.*@' | grep -v grep | wc -l)
if [ "$REMAINING" -gt 0 ]; then
  # Second attempt with SIGKILL
  ps aux | grep -- '--agent-id.*@' | grep -v grep | awk '{print $2}' | xargs kill -9 2>/dev/null
fi
```

### Step 3: Close agent tmux panes (if tmux is available)

After killing processes, close the now-empty tmux panes. Skip this step if tmux is not installed or not running.

```bash
# Check if we're in tmux
if [ -n "$TMUX" ] && command -v tmux &>/dev/null; then
  # Get current pane ID (the orchestrator)
  CURRENT_PANE=$(tmux display-message -p '#{pane_id}')

  # Kill all other panes in the current window
  tmux list-panes -F '#{pane_id}' | while read pane; do
    if [ "$pane" != "$CURRENT_PANE" ]; then
      tmux kill-pane -t "$pane" 2>/dev/null
    fi
  done
fi
```

### Step 4: Clean up team and task files

```bash
# Remove all team directories
rm -rf ~/.claude/teams/*/
# Remove all task directories
rm -rf ~/.claude/tasks/*/
```

If `TeamDelete` is available and works, use that instead. But if it fails (e.g., "active members" error), fall back to the `rm -rf` approach above.

### Step 5: Report

Print a concise summary:
- How many agent processes were killed
- How many tmux panes were closed
- Team name that was cleaned up
- Confirm: "Swarm fully stopped."

## Rules

1. **Speed is priority** — do not ask for confirmation, do not wait for graceful shutdown
2. **Kill processes first** — always `kill -9`, never rely on shutdown_request
3. **Close panes second** — clean up the visual clutter
4. **Clean files last** — remove team/task state
5. **Never fail silently** — if something can't be killed or cleaned, report it
6. **Idempotent** — safe to run even if no swarm is active (just reports "No active swarm found")
