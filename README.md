# Claude Swarm

> Multi-agent team orchestration for [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Launch coordinated teams of specialized AI agents that work in parallel — with live tmux visibility.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Claude Code Plugin](https://img.shields.io/badge/Claude%20Code-Plugin-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)

```
┌──────────────┬──────────────────┐
│              │  architect   │   │
│              ├─────┬────┬───┤   │
│  orchestrator│ fe  │ be │dev│   │
│   (you)      ├─────┴────┴───┤   │
│              │  test-lead   │   │
└──────────────┴──────────────────┘
```

## Getting Started

### Step 1: Install the plugin

```bash
claude plugin marketplace add Akash-pugazh/claude-swarm
claude plugin install claude-swarm
```

### Step 2: Run setup (first time only)

Inside Claude Code:

```
/swarm-setup
```

This automatically handles everything — installs tmux, configures settings, sets up status line, generates default config. Nothing to do manually.

### Step 3: Start building

```
/swarm build a real-time dashboard
```

Or use a template:

```
/swarm --template nextjs-saas
```

## Commands

| Command | Description |
|---------|-------------|
| `/swarm-setup` | One-time setup — installs deps, configures everything |
| `/swarm [description]` | Launch a team to build something |
| `/swarm [plan.md]` | Launch from an existing plan file |
| `/swarm --template <name>` | Use a pre-built project template |
| `/swarm --list-templates` | Browse available templates |
| `/swarm-status` | Check progress of running swarm |
| `/swarm-stop` | Instantly kill all agents and clean up |
| `/swarm-history` | View past swarm runs |

## Features

### Project Templates

Skip the planning phase entirely with pre-built templates:

```
/swarm --list-templates

Available Templates:

  nextjs-saas          Next.js SaaS — auth, payments, dashboard, API
  react-native-app     React Native — navigation, auth, API integration
  python-api           Python REST API — FastAPI, PostgreSQL, Docker
  chrome-extension     Chrome Extension — Manifest V3, popup, content scripts
  fullstack-monorepo   Fullstack Monorepo — Turborepo, web + API + mobile
```

```
/swarm --template python-api
```

### Smart Team Composition

Auto-selects the right agent roles based on your project. 15 built-in roles:

| Role | Specialty |
|------|-----------|
| `architect` | System design, DB schema, API contracts |
| `researcher` | Tech stack research, library comparison |
| `senior-fullstack-engineer` | Full-stack implementation |
| `frontend-engineer` | React/Next.js, UI, state management |
| `backend-engineer` | APIs, services, auth, database |
| `firmware-developer` | ESP-IDF, embedded C/C++, MQTT |
| `devops-engineer` | Docker, CI/CD, deployment |
| `test-lead` | Test strategy, unit/integration/E2E |
| `code-reviewer` | Code review standards, quality gates |
| `tech-writer` | Documentation, API docs, guides |
| `security-auditor` | OWASP, threat modeling, pen testing |
| `performance-engineer` | Load testing, profiling, optimization |
| `iot-specialist` | IoT architecture, telemetry pipelines |
| `embedded-systems-engineer` | RTOS, hardware abstraction |
| `cloud-architect` | Cloud infra, serverless, scaling |

### Custom Agent Roles

Define your own roles in `swarm.config.json`:

```json
{
  "customRoles": {
    "ml-engineer": {
      "specialty": "ML pipelines, model training, MLOps",
      "useWhen": "Project involves machine learning",
      "systemPrompt": "You are an ML engineer specializing in production ML systems..."
    },
    "game-developer": {
      "specialty": "Game logic, physics, rendering",
      "useWhen": "Project is a game or interactive experience",
      "systemPrompt": "You are a game developer..."
    }
  }
}
```

Custom roles are treated identically to built-in roles during team composition.

### tmux Pane Layout

Orchestrator on the left, agents tiled on the right:

```
2 agents:          3 agents:          6 agents:
┌─────┬─────┐     ┌─────┬─────┐     ┌─────┬────────┐
│     │ A1  │     │     │ A1  │     │     │A1│A2│A3│
│     ├─────┤     │     ├─────┤     │     ├──┴──┴──┤
│MAIN │ A2  │     │MAIN │ A2  │     │MAIN │A4│A5│A6│
│     │     │     │     ├─────┤     │     │  │  │  │
│     │     │     │     │ A3  │     │     │  │  │  │
└─────┴─────┘     └─────┴─────┘     └─────┴──┴──┴──┘
```

**Pane keyboard shortcuts** (tmux prefix is `Ctrl+B`):

| Shortcut | Action |
|----------|--------|
| `prefix + n` | Next agent pane |
| `prefix + p` | Previous agent pane |
| `prefix + m` | Jump to main orchestrator |
| `prefix + z` | Zoom/unzoom current pane |

### Live Status Line

See swarm progress in Claude Code's bottom status bar:

```
[Swarm: 4/6 tasks | 3 agents active]
```

Configured automatically by `/swarm-setup`.

### Agent Logs

Every agent writes progress logs to `.swarm/logs/{agent-name}.md`:

```
.swarm/logs/
├── architect.md
├── frontend-core.md
├── backend-engineer.md
└── test-lead.md
```

Review what each agent did, troubleshoot issues, or reference decisions.

### Run History

Every swarm run is saved to `.swarm/history/`. View past runs:

```
/swarm-history

╔══════════════════════════════════════════════════════════╗
║                     SWARM HISTORY                        ║
╠══════════════════════════════════════════════════════════╣
║  #  │ Date       │ Project       │ Agents │ Tasks │ Status║
║  1  │ 2026-03-14 │ chronotask    │ 6      │ 6/6   │ ✅    ║
║  2  │ 2026-03-12 │ iot-dashboard │ 4      │ 4/4   │ ✅    ║
╚══════════════════════════════════════════════════════════╝
```

### Sound & Desktop Notifications

Get notified when your swarm finishes:
- **macOS**: Native system sounds + notification center
- **Linux**: PulseAudio/ALSA sounds + libnotify
- **tmux**: Status bar flashes green (success) or red (error)
- **Fallback**: Terminal bell

Configurable in `swarm.config.json`:
```json
{
  "notifications": {
    "sound": true,
    "desktop": true,
    "onComplete": true,
    "onError": true,
    "onAgentFinish": false
  }
}
```

## Configuration

### `swarm.config.json`

Create in your project root to customize behavior. Run `/swarm-setup` to generate a default config.

```jsonc
{
  // Team settings
  "team": {
    "minAgents": 3,
    "maxAgents": 10,
    "defaultRoles": [],          // always include these roles
    "excludeRoles": [],          // never include these roles
    "preferredModel": {
      "architect": "opus",       // use opus for critical design work
      "researcher": "haiku",     // use haiku for research (cheaper)
      "default": "sonnet"        // default for all other roles
    }
  },

  // tmux layout
  "tmux": {
    "enabled": true,
    "mainPanePercent": 50,       // orchestrator pane width
    "maxPanesPerRow": 3          // max agents per row on right side
  },

  // Agent logs
  "logs": {
    "enabled": true,
    "directory": ".swarm/logs"
  },

  // Run history
  "history": {
    "enabled": true,
    "directory": ".swarm/history",
    "maxEntries": 50
  },

  // Notifications
  "notifications": {
    "sound": true,
    "desktop": true,
    "onComplete": true,
    "onError": true,
    "onAgentFinish": false       // notify per agent? (noisy)
  },

  // Status line
  "statusLine": {
    "enabled": true,
    "format": "[Swarm: {completed}/{total} tasks | {activeAgents} agents]"
  },

  // Custom agent roles
  "customRoles": {}
}
```

### Claude Code Settings (`~/.claude/settings.json`)

These are configured automatically by `/swarm-setup`:

```jsonc
{
  "env": { "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1" },
  "teammateMode": "tmux",
  "statusLine": { "type": "command", "command": "bash <path>/statusline.sh" },
  "enabledPlugins": { "claude-swarm@claude-swarm": true }
}
```

## What `/swarm-setup` Configures

| What | How |
|------|-----|
| Homebrew (macOS) | Installs with permission |
| tmux | Auto-installs via package manager |
| Node.js / Git | Installs if missing |
| `settings.json` | Adds agent teams, tmux mode, status line, permissions |
| `CLAUDE.md` | Optionally adds swarm preferences |
| `swarm.config.json` | Optionally generates default config |

## Troubleshooting

| Problem | Solution |
|---------|----------|
| "Agent teams not available" | Run `/swarm-setup` or add `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS: "1"` to settings |
| No tmux panes appearing | Ensure `teammateMode: "tmux"` in settings + inside tmux session |
| Permission prompts everywhere | Run `/swarm-setup` to add recommended permissions |
| Agents stuck after `/swarm-stop` | `ps aux \| grep agent-id` then `kill -9` remaining |
| Plugin not in `/help` | Run `claude plugin list` to verify installed |
| No status line | Run `/swarm-setup` to configure status line |
| No notifications | Check `notifications.sound` in `swarm.config.json` |

## Uninstall

```bash
claude plugin uninstall claude-swarm
claude plugin marketplace remove claude-swarm
```

## Plugin Structure

```
claude-swarm/
├── .claude-plugin/
│   └── marketplace.json
├── plugins/
│   └── claude-swarm/
│       ├── .claude-plugin/
│       │   └── plugin.json
│       ├── commands/
│       │   ├── swarm.md              # /swarm — launch agents
│       │   ├── swarm-stop.md         # /swarm-stop — kill agents
│       │   ├── swarm-status.md       # /swarm-status — check progress
│       │   ├── swarm-setup.md        # /swarm-setup — first-time config
│       │   └── swarm-history.md      # /swarm-history — past runs
│       ├── skills/
│       │   └── swarm/
│       │       └── SKILL.md
│       ├── templates/
│       │   ├── nextjs-saas.json
│       │   ├── react-native-app.json
│       │   ├── python-api.json
│       │   ├── chrome-extension.json
│       │   └── fullstack-monorepo.json
│       ├── scripts/
│       │   ├── statusline.sh
│       │   └── notify.sh
│       └── swarm.config.default.json
├── README.md
├── CONTRIBUTING.md
├── CHANGELOG.md
└── LICENSE
```

## Contributing

1. Fork the repo
2. Edit files under `plugins/claude-swarm/`
3. Test locally: `claude --plugin-dir ./plugins/claude-swarm`
4. Validate: `claude plugin validate ./plugins/claude-swarm`
5. Submit a PR

See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

## License

[MIT](LICENSE)

## Credits

Built by [@Akash-pugazh](https://github.com/Akash-pugazh) for the Claude Code community.
