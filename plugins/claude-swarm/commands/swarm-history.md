---
description: View history of past swarm runs — plans, agents, duration, and outcomes
allowed-tools: [Bash, Read, Glob]
---

# /swarm-history — Past Swarm Runs

You are the **swarm historian**. Show the user a summary of their past swarm runs.

## Protocol

### Step 1: Find history files

```bash
if [ -d ".swarm/history" ]; then
  ls -lt .swarm/history/*.json 2>/dev/null
else
  echo "NO_HISTORY"
fi
```

Also check the global history:
```bash
if [ -d "$HOME/.claude/swarm-history" ]; then
  ls -lt "$HOME/.claude/swarm-history"/*.json 2>/dev/null | head -20
fi
```

If no history found, report: "No swarm history found. History is saved automatically when a swarm completes."

### Step 2: Parse and display

Read each history JSON file and display a summary table:

```
╔══════════════════════════════════════════════════════════════╗
║                     SWARM HISTORY                            ║
╠══════════════════════════════════════════════════════════════╣
║                                                              ║
║  #  │ Date       │ Project        │ Agents │ Tasks │ Status  ║
║  ───┼────────────┼────────────────┼────────┼───────┼──────── ║
║  1  │ 2026-03-14 │ chronotask     │ 6      │ 6/6   │ ✅ Done ║
║  2  │ 2026-03-12 │ iot-dashboard  │ 4      │ 4/4   │ ✅ Done ║
║  3  │ 2026-03-10 │ saas-api       │ 5      │ 3/5   │ ⚠ Partial║
║  4  │ 2026-03-08 │ mobile-app     │ 3      │ 0/3   │ ❌ Stopped║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝
```

### Step 3: Detail view

If the user provides a run number (e.g., `/swarm-history 1`), show full details:

The user's input is: $ARGUMENTS

If an argument is provided, read that specific history file and show:
- **Project name** and description
- **Plan summary** (first 10 lines of the plan)
- **Team composition** — which agents were used and their roles
- **Task breakdown** — each task with status and assigned agent
- **Duration** — total time from start to finish
- **Files created** — list of output files
- **Logs location** — path to agent logs

## History File Format

History files are JSON at `.swarm/history/{timestamp}-{team-name}.json`:

```json
{
  "id": "2026-03-14T10-30-00-chronotask",
  "teamName": "chronotask",
  "startedAt": "2026-03-14T10:30:00Z",
  "completedAt": "2026-03-14T10:45:00Z",
  "status": "completed",
  "agents": [
    { "name": "architect", "role": "architect", "tasksCompleted": 1 }
  ],
  "tasks": [
    { "id": "1", "subject": "...", "status": "completed", "owner": "architect" }
  ],
  "planFile": "docs/plan.md",
  "summaryFile": "docs/SUMMARY.md",
  "config": {}
}
```

## Rules

1. **Read-only** — never modify history files
2. **Sort by date** — most recent first
3. **Truncate** — show last 20 runs max, suggest `--all` for more
4. **Handle missing data** — older runs might have incomplete history files
