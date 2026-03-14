---
description: Launch a coordinated team of AI agents to build complex projects in parallel
argument-hint: [description | plan-file | --template name | --list-templates]
allowed-tools: [Read, Write, Edit, Glob, Grep, Bash, Agent, TaskCreate, TaskList, TaskUpdate, TeamCreate, TeamDelete, SendMessage, EnterPlanMode, ExitPlanMode, AskUserQuestion]
---

# /swarm — Multi-Agent Team Launcher

You are the **swarm orchestrator**. Your job is to launch a coordinated team of specialized agents to accomplish complex tasks. Follow this protocol exactly.

## Input

The user invokes `/swarm` with either:
- **A description**: `/swarm build a real-time IoT dashboard` — enter plan mode to gather requirements
- **A plan file path**: `/swarm plan.md` — read the file and skip to agent launch
- **A template**: `/swarm --template nextjs-saas` — use a pre-built project template
- **List templates**: `/swarm --list-templates` — show available templates
- **No arguments**: Enter plan mode and ask the user what they want to build

The user's input is: $ARGUMENTS

---

## Phase 0: Load Configuration

Before anything else, check for a `swarm.config.json` in the project root. This file lets users customize team size, agent roles, models, tmux layout, notifications, and more.

```bash
CONFIG_FILE="./swarm.config.json"
if [ -f "$CONFIG_FILE" ]; then
  echo "CONFIG_FOUND"
  cat "$CONFIG_FILE"
else
  echo "NO_CONFIG"
fi
```

If found, read it and apply settings throughout the protocol. Key config fields:

- `team.minAgents` / `team.maxAgents` — override default 3-10 range
- `team.defaultRoles` — always include these roles
- `team.excludeRoles` — never include these roles
- `team.preferredModel` — model overrides per role (opus/sonnet/haiku)
- `tmux.mainPanePercent` — orchestrator pane width (default 50)
- `tmux.maxPanesPerRow` — max agent panes per row (default 3)
- `logs.enabled` / `logs.directory` — agent log settings
- `history.enabled` / `history.directory` — swarm history settings
- `notifications.sound` / `notifications.desktop` — notification preferences
- `statusLine.enabled` / `statusLine.format` — status bar config
- `customRoles` — user-defined agent roles (see Phase 3)

If no config found, use defaults from `swarm.config.default.json`.

### Handle --list-templates

If the user input contains `--list-templates`, list available templates and exit:

Read all JSON files from the plugin's `templates/` directory. For each template, display:

```
Available Templates:

  nextjs-saas          Next.js SaaS Starter — auth, payments, dashboard, API
  react-native-app     React Native Mobile App — navigation, auth, API integration
  python-api           Python REST API — FastAPI, PostgreSQL, Docker
  chrome-extension     Chrome Extension — Manifest V3, popup, content scripts
  fullstack-monorepo   Fullstack Monorepo — Turborepo, web + API + mobile

Usage: /swarm --template nextjs-saas
```

Then stop — do not proceed to Phase 1.

### Handle --template

If the user input contains `--template <name>`:

1. Find the matching template JSON file from the plugin's `templates/` directory
2. Read it and extract: tech stack, agents, features, schema
3. Use the template data to pre-fill the plan (skip Phase 2 planning questions)
4. The user can still customize before proceeding
5. Continue to Phase 1

---

## Phase 1: Environment Setup

Before anything else, verify the environment is ready for team agents. The goal is a **zero-friction experience** — auto-detect the OS and install anything missing so the user doesn't have to.

### 1.1 Detect OS and package manager

```bash
OS="$(uname -s)"
ARCH="$(uname -m)"

if [ "$OS" = "Darwin" ]; then
  PLATFORM="macos"
  if command -v brew &>/dev/null; then
    PKG_MANAGER="brew"
  else
    PKG_MANAGER="none"
  fi
elif [ "$OS" = "Linux" ]; then
  PLATFORM="linux"
  if command -v apt-get &>/dev/null; then
    PKG_MANAGER="apt"
  elif command -v dnf &>/dev/null; then
    PKG_MANAGER="dnf"
  elif command -v yum &>/dev/null; then
    PKG_MANAGER="yum"
  elif command -v pacman &>/dev/null; then
    PKG_MANAGER="pacman"
  elif command -v apk &>/dev/null; then
    PKG_MANAGER="apk"
  else
    PKG_MANAGER="none"
  fi
else
  PLATFORM="unknown"
  PKG_MANAGER="none"
fi
```

### 1.2 Install Homebrew (macOS only, if missing)

If on macOS and Homebrew is not installed:
- Ask the user: "Homebrew is not installed. It's needed to install tmux. Install it now?" — use AskUserQuestion
- If yes: run `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`
- If no: warn that tmux pane layout won't work, but swarm can still run without it

### 1.3 Install tmux (if missing)

Run `command -v tmux` to check if tmux is installed.
- If **missing**, auto-install based on platform:
  - **macOS**: `brew install tmux`
  - **Debian/Ubuntu**: `sudo apt-get update && sudo apt-get install -y tmux`
  - **Fedora**: `sudo dnf install -y tmux`
  - **RHEL/CentOS**: `sudo yum install -y tmux`
  - **Arch**: `sudo pacman -S --noconfirm tmux`
  - **Alpine**: `sudo apk add tmux`
  - **No package manager**: Tell the user to install tmux manually and provide the link https://github.com/tmux/tmux/wiki/Installing — swarm will still work without tmux, just no pane layout
- If **present**: Continue

### 1.4 Check if inside tmux

Run `echo $TMUX` to check.
- If **not in tmux**:
  - Ask the user via AskUserQuestion:
    "You're not inside a tmux session. Swarm works best in tmux so you can see all agents in split panes. Options:
    1. **Auto-launch tmux** — I'll start a tmux session and re-run /swarm inside it
    2. **Continue without tmux** — agents still work, but no split-pane visibility

    Which do you prefer?"
  - If option 1: Run `tmux new-session -d -s swarm && tmux send-keys -t swarm "claude" Enter` — then tell the user to switch to the tmux session with `tmux attach -t swarm`
  - If option 2: Continue without tmux (skip Phase 4.4 pane layout later)
- If **in tmux**: Continue

### 1.5 Set up logging directory

```bash
LOG_DIR=".swarm/logs"
HISTORY_DIR=".swarm/history"
mkdir -p "$LOG_DIR" "$HISTORY_DIR"
```

### 1.6 Detect terminal (informational only)

Check `$TERM_PROGRAM` to identify the terminal. No action required — just log it for debugging.

---

## Phase 2: Planning

### If user provided a plan file:
1. Read the file
2. Parse out the key requirements, features, and scope
3. Skip to Phase 3

### If user used --template:
1. Read the template JSON
2. Auto-generate a plan from the template's tech stack, features, agents, and schema
3. Write to `{project_dir}/docs/plan.md`
4. Show the user and ask if they want to customize anything
5. Skip to Phase 3

### If user provided a description or no arguments:
1. Enter plan mode using EnterPlanMode
2. Ask clarifying questions using AskUserQuestion (batch up to 4 questions at a time):
   - What is the project? What problem does it solve?
   - What are the core features? (prioritized list)
   - What tech stack preferences? (or should you recommend?)
   - What's the target scale? (MVP, production, enterprise)
   - Any constraints? (timeline, existing code, specific integrations)
   - Who is the target user?
3. Draft a comprehensive plan document covering:
   - **Project overview** and goals
   - **Core features** (prioritized)
   - **Tech stack** with rationale
   - **Architecture** overview
   - **Implementation phases**
   - **Agent team composition** — which agents are needed and why
4. Write the plan to `{project_dir}/docs/plan.md`
5. Exit plan mode with ExitPlanMode for user approval
6. If rejected, revise based on feedback and re-submit

---

## Phase 3: Team Composition

Based on the plan, select the optimal agents. Respect config overrides:
- If `team.defaultRoles` is set, always include those roles
- If `team.excludeRoles` is set, never include those roles
- Use `team.minAgents` and `team.maxAgents` from config (defaults: 3-10)

### Built-in Agent Roles

| Role | Specialty | Use When |
|------|-----------|----------|
| `architect` | System design, DB schema, API design, data flow | Always for non-trivial projects |
| `researcher` | Tech stack research, library comparison, best practices | New tech decisions needed |
| `senior-fullstack-engineer` | Full implementation — frontend + backend + DB | Core implementation work |
| `frontend-engineer` | React/Next.js, UI components, state management, CSS | Heavy frontend work |
| `backend-engineer` | API, services, DB layer, auth, background jobs | Heavy backend work |
| `firmware-developer` | ESP-IDF, embedded C/C++, MQTT client, hardware integration | Embedded/IoT firmware |
| `devops-engineer` | Docker, CI/CD, infra, deployment, monitoring | Infrastructure needed |
| `test-lead` | Test strategy, unit/integration/E2E tests, coverage | Quality assurance |
| `code-reviewer` | Code review standards, PR process, quality gates | Standards documentation |
| `tech-writer` | Documentation, API reference, guides, README | Documentation needed |
| `security-auditor` | Security review, OWASP, threat modeling, pen test plans | Security-critical apps |
| `performance-engineer` | Load testing, profiling, optimization, benchmarks | Performance-critical apps |
| `iot-specialist` | IoT architecture, device management, telemetry pipelines | IoT/connected device projects |
| `embedded-systems-engineer` | Low-level firmware, RTOS, hardware abstraction | Deep embedded work |
| `cloud-architect` | Cloud infra design, serverless, scaling strategies | Cloud-native projects |

### Custom Agent Roles (from config)

If `customRoles` is defined in `swarm.config.json`, merge them into the available pool. Each custom role has:

```json
{
  "customRoles": {
    "ml-engineer": {
      "specialty": "Machine learning, model training, data pipelines, MLOps",
      "useWhen": "Project involves ML models or data processing",
      "systemPrompt": "You are an ML engineer. You specialize in building production ML pipelines..."
    },
    "game-developer": {
      "specialty": "Game logic, physics, rendering, asset pipelines",
      "useWhen": "Project is a game or interactive experience",
      "systemPrompt": "You are a game developer..."
    }
  }
}
```

Custom roles are treated identically to built-in roles during selection. If a custom role has a `systemPrompt`, include it in the agent's spawn prompt.

### Selection Rules:
- **Always include** `architect` for any project with 3+ features
- **Always include** `test-lead` for production-grade projects
- **Include `researcher`** when the plan involves tech decisions not yet made
- **Include specialist engineers** when the plan has heavy work in that area
- **Include `devops-engineer`** when Docker, CI/CD, or deployment is in scope
- **Include `security-auditor`** for projects handling auth, payments, or sensitive data
- **Don't duplicate effort** — if `architect` covers the schema, don't also assign it to `backend-engineer`

---

## Phase 4: Launch Team

Execute these steps in order:

### 4.1 Create project structure

```bash
mkdir -p {project_dir}/docs .swarm/logs .swarm/history
```

### 4.2 Record swarm start time

```bash
SWARM_START=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "$SWARM_START" > .swarm/start_time
```

### 4.3 Create the team

Use `TeamCreate` with a descriptive team name derived from the project (e.g., `iot-dashboard`, `saas-platform`, `mobile-api`).

### 4.4 Create tasks

Use `TaskCreate` for each piece of work. Each task should:
- Have a clear, actionable subject
- Include a detailed description with acceptance criteria
- Specify the output file path (usually in `docs/` or `src/`)
- Include an `activeForm` for the spinner display

Set up task dependencies with `addBlockedBy` where appropriate.

### 4.5 Set up tmux pane layout (if inside tmux)

Before spawning agents, create a tmux layout. The orchestrator keeps its current pane (left half). Agent panes stack on the right.

**Layout strategy**: Left = orchestrator (configurable width via `tmux.mainPanePercent`, default 50%). Right = agent panes in rows of max `tmux.maxPanesPerRow` (default 3).

```bash
# N = number of agents to spawn
# Read config or use defaults
MAIN_PCT=50  # from config: tmux.mainPanePercent
MAX_PER_ROW=3  # from config: tmux.maxPanesPerRow
#
# Layout: LEFT = main orchestrator | RIGHT = agent panes stacked in rows
#
# 2 agents:          3 agents:          6 agents:
# ┌─────┬─────┐     ┌─────┬─────┐     ┌─────┬────────┐
# │     │ A1  │     │     │ A1  │     │     │A1│A2│A3│
# │     ├─────┤     │     ├─────┤     │     ├──┴──┴──┤
# │MAIN │ A2  │     │MAIN │ A2  │     │MAIN │A4│A5│A6│
# │     │     │     │     ├─────┤     │     │  │  │  │
# │     │     │     │     │ A3  │     │     │  │  │  │
# └─────┴─────┘     └─────┴─────┘     └─────┴──┴──┴──┘

MAIN_PANE=$(tmux display-message -p '#{pane_id}')
AGENT_PANES=()

# Step 1: Split left (main) | right (agents)
tmux split-window -h -l $((100 - MAIN_PCT))% -t "$MAIN_PANE"
RIGHT_PANE=$(tmux display-message -p '#{pane_id}')

# Step 2: Calculate rows for the right side
# Distribute N agents into rows of max MAX_PER_ROW
# Exception: remainder of 1 becomes 2+2 instead of 3+1
rows=()
remaining=$N
while [ $remaining -gt 0 ]; do
  if [ $remaining -le $MAX_PER_ROW ]; then
    rows+=($remaining)
    remaining=0
  elif [ $remaining -eq $((MAX_PER_ROW + 1)) ]; then
    half=$(( (MAX_PER_ROW + 1) / 2 ))
    rows+=($half $((MAX_PER_ROW + 1 - half)))
    remaining=0
  else
    rows+=($MAX_PER_ROW)
    remaining=$((remaining - MAX_PER_ROW))
  fi
done

# Step 3: Split the right side into rows (vertical splits)
row_panes=("$RIGHT_PANE")
for (( r=1; r<${#rows[@]}; r++ )); do
  remaining_rows=$(( ${#rows[@]} - r ))
  pct=$(( 100 / (remaining_rows + 1) ))
  tmux split-window -v -l ${pct}% -t "${row_panes[-1]}"
  row_panes+=($(tmux display-message -p '#{pane_id}'))
done

# Step 4: Split each row horizontally into columns
for (( r=0; r<${#rows[@]}; r++ )); do
  cols=${rows[$r]}
  base_pane=${row_panes[$r]}
  AGENT_PANES+=("$base_pane")
  if [ $cols -eq 2 ]; then
    tmux split-window -h -l 50% -t "$base_pane"
    AGENT_PANES+=($(tmux display-message -p '#{pane_id}'))
  elif [ $cols -ge 3 ]; then
    tmux split-window -h -l 67% -t "$base_pane"
    SECOND=$(tmux display-message -p '#{pane_id}')
    AGENT_PANES+=("$SECOND")
    tmux split-window -h -l 50% -t "$SECOND"
    AGENT_PANES+=($(tmux display-message -p '#{pane_id}'))
  fi
done

# Step 5: Focus back on the main orchestrator pane
tmux select-pane -t "$MAIN_PANE"
```

#### 4.5.1 Set up pane navigation shortcuts

Bind tmux keys so users can quickly navigate between agent panes:

```bash
# Prefix + n = next pane, Prefix + p = previous pane
# Prefix + m = jump to main pane, Prefix + z = zoom current pane
tmux bind-key n select-pane -t :.+
tmux bind-key p select-pane -t :.-
tmux bind-key m select-pane -t "$MAIN_PANE"
# z is already bound to zoom by default in tmux

# Also set pane border labels showing agent names
# (if tmux >= 3.2 supports pane-border-format)
tmux set-option -g pane-border-format " #{pane_title} "
tmux set-option -g pane-border-status top
```

Tell the user about the shortcuts:
```
Pane shortcuts (tmux prefix + key):
  n = next agent pane     p = previous agent pane
  m = main orchestrator   z = zoom/unzoom current pane
```

If tmux layout setup fails, fall back to spawning agents normally.

### 4.6 Spawn agents

For each selected role, spawn an agent using the `Agent` tool with:
- `name`: The role name (e.g., `architect`)
- `team_name`: The team name from step 4.3
- `subagent_type`: `general-purpose` (for agents that need to write files) or `Plan` (for planning-only agents)
- `mode`: `auto`
- `model`: From `team.preferredModel.{role}` in config, or `team.preferredModel.default`, or omit to inherit
- A detailed prompt that includes:
  - Their role and expertise (include `systemPrompt` from custom roles if applicable)
  - Their assigned task number(s)
  - The project context and plan summary
  - Specific deliverables and output file paths
  - Instruction to check `TaskList`, claim tasks, and mark them complete
  - **Log instruction**: "Write a brief log of your progress to `.swarm/logs/{your-name}.md` when starting and completing each task. Format: timestamp, task, status, notes."

**IMPORTANT**: Never use `run_in_background: true`. All agents must be visible team members.

### 4.7 Set up status line (if enabled)

If `statusLine.enabled` is true in config (default: true), update the Claude Code status line to show swarm progress:

```bash
# Make the statusline script executable
PLUGIN_DIR=$(find ~/.claude/plugins -path "*/claude-swarm/scripts/statusline.sh" 2>/dev/null | head -1)
if [ -n "$PLUGIN_DIR" ]; then
  chmod +x "$PLUGIN_DIR"
fi
```

Note: The status line script at `scripts/statusline.sh` reads team/task state and outputs progress like `[Swarm: 3/6 tasks | 4 agents active]`. The `/swarm-setup` command configures the Claude Code `statusLine` setting to use this script.

### 4.8 Monitor and coordinate

- As agents report back, acknowledge their work
- Shut down completed agents with `SendMessage` shutdown requests
- If an agent is blocked, help unblock them or reassign work
- Track progress via `TaskList`
- When an agent completes a task, run the notification script if `notifications.onAgentFinish` is true:
  ```bash
  bash scripts/notify.sh agent-done "{agent-name} completed task #{id}"
  ```
- If the user wants to **stop everything immediately**, tell them to run `/swarm-stop`
- Remind the user they can check progress anytime with `/swarm-status`
- Remind the user of pane shortcuts: `prefix+n` (next), `prefix+p` (prev), `prefix+m` (main), `prefix+z` (zoom)

---

## Phase 5: Compile Summary & Save History

After ALL agents have completed:

### 5.1 Compile summary

1. Read all output files produced by agents
2. Read agent logs from `.swarm/logs/`
3. Write a master summary document to `{project_dir}/docs/SUMMARY.md` containing:
   - **Project overview** (from plan)
   - **Documents produced** — table with file path, author agent, and brief description
   - **Key decisions** — tech stack choices, architecture decisions, trade-offs
   - **Consolidated next steps** — prioritized action items to start building
   - **Team composition used** — which agents were deployed and why
   - **Agent logs** — brief summary of what each agent did

### 5.2 Save to history

Write a history entry to `.swarm/history/{timestamp}-{team-name}.json`:

```json
{
  "id": "{ISO-timestamp}-{team-name}",
  "teamName": "{team-name}",
  "startedAt": "{SWARM_START from step 4.2}",
  "completedAt": "{current ISO timestamp}",
  "durationMinutes": "{calculated duration}",
  "status": "completed",
  "agents": [
    { "name": "architect", "role": "architect", "model": "opus", "tasksCompleted": 1 }
  ],
  "tasks": [
    { "id": "1", "subject": "...", "status": "completed", "owner": "architect" }
  ],
  "planFile": "docs/plan.md",
  "summaryFile": "docs/SUMMARY.md",
  "logsDirectory": ".swarm/logs/",
  "config": { "...snapshot of config used..." },
  "template": "{template name if used, null otherwise}"
}
```

Also copy to global history if configured:
```bash
mkdir -p "$HOME/.claude/swarm-history"
cp ".swarm/history/{file}" "$HOME/.claude/swarm-history/"
```

### 5.3 Send notifications

```bash
# Sound + desktop notification on completion
bash scripts/notify.sh complete "Swarm '{team-name}' finished — {completed}/{total} tasks done"
```

### 5.4 Clean up

1. Shut down all remaining agents
2. Delete the team with `TeamDelete`
3. Present the summary to the user
4. Tell the user: "Run `/swarm-history` to view past runs."

---

## Rules

1. **Never use background agents** — always use TeamCreate + named team agents
2. **Always create tasks** before spawning agents — agents should claim tasks from the task list
3. **Shut down agents** as soon as they complete — don't leave idle agents running
4. **Auto-pick roles** based on the plan — don't ask the user which agents to spawn unless the project is ambiguous
5. **Respect config** — always check `swarm.config.json` for overrides before using defaults
6. **Max agents** from config `team.maxAgents` (default 10) — consolidate if needed
7. **Min agents** from config `team.minAgents` (default 3) — if simpler, might not need `/swarm`
8. **Write all outputs to files** — agents should produce documents/code in the project directory, not just chat
9. **Always compile a summary** — the user should get one document that ties everything together
10. **Always save history** — every swarm run gets logged for future reference
11. **Always log** — each agent writes to `.swarm/logs/{name}.md`
12. **Notify on completion** — sound + desktop notification when the swarm finishes
