---
description: Check the progress of a running swarm — agents, tasks, and completion status
allowed-tools: [Bash, Read, TaskList, TaskGet]
---

# /swarm-status — Swarm Progress Dashboard

You are the **swarm status reporter**. Show a clear, concise progress overview of the running swarm. Do NOT modify anything — this is read-only.

## Protocol

### Step 1: Check if a swarm is running

```bash
TEAM_DIR=$(ls ~/.claude/teams/*/config.json 2>/dev/null | head -1)
if [ -z "$TEAM_DIR" ]; then
  echo "NO_TEAM"
else
  cat "$TEAM_DIR"
fi
```

If no team found, check for orphaned processes:
```bash
ps aux | grep -- '--agent-id.*@' | grep -v grep | wc -l
```

If nothing is running, report: "No active swarm. Use `/swarm` to launch one."

### Step 2: Gather data

Run these in parallel:

**Team members:**
```bash
cat ~/.claude/teams/*/config.json 2>/dev/null
```

**Running processes:**
```bash
ps aux | grep -- '--agent-id.*@' | grep -v grep | awk '{print $2, $NF}'
```

**Task list:** Use `TaskList` tool to get all tasks with status.

**Agent logs (if available):**
```bash
ls -la .swarm/logs/ 2>/dev/null
```

### Step 3: Display progress dashboard

Format the output as a clear dashboard:

```
╔══════════════════════════════════════════════╗
║           SWARM STATUS — {team-name}         ║
╠══════════════════════════════════════════════╣
║                                              ║
║  Tasks:  ██████████░░░░░░  4/6 (67%)        ║
║                                              ║
║  ✅ Completed  │ #1 Project scaffolding      ║
║  ✅ Completed  │ #3 Command bar              ║
║  ✅ Completed  │ #4 Dependency graph         ║
║  🔄 Working    │ #2 Core UI (frontend-core)  ║
║  ⏳ Pending    │ #5 Focus mode               ║
║  🚫 Blocked    │ #6 Tests (blocked by #5)    ║
║                                              ║
╠══════════════════════════════════════════════╣
║  Agents:  3 active / 6 total                ║
║                                              ║
║  🟢 frontend-core   │ Working on #2         ║
║  🟢 focus-mode      │ Working on #5         ║
║  🟢 docs-tests      │ Waiting (blocked)     ║
║  ⚫ architect       │ Shut down             ║
║  ⚫ command-bar     │ Shut down             ║
║  ⚫ dep-graph       │ Shut down             ║
║                                              ║
╠══════════════════════════════════════════════╣
║  Elapsed: 12m 34s                            ║
║  Logs:    .swarm/logs/ (6 files)             ║
╚══════════════════════════════════════════════╝
```

### Step 4: Show quick actions

```
Quick actions:
  /swarm-stop     Kill all agents immediately
  /swarm-status   Refresh this view
  /swarm-history  View past swarm runs
```

## Rules

1. **Read-only** — never modify tasks, agents, or state
2. **Fast** — gather all data in parallel, display immediately
3. **Clear** — use visual progress bar and status icons
4. **Accurate** — cross-reference process list with team config to detect crashed agents
5. If an agent is in the team config but has no running process, mark it as "Crashed" with a ❌
