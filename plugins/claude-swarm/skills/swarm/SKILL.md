---
name: swarm
description: This skill should be used when the user asks to "launch a team", "use multiple agents", "build with a swarm", "parallelize work", "spawn agents", "use a template", "check swarm status", "stop agents", "view swarm history", or discusses multi-agent orchestration, team coordination, or parallel agent execution. Provides guidance on using /swarm commands and configuration.
version: 1.0.0
---

# Swarm — Multi-Agent Team Orchestration

This skill provides context for multi-agent team orchestration in Claude Code.

## When This Skill Applies

This skill activates when the user wants to:
- Launch multiple agents to work on a project in parallel
- Coordinate a team of specialized AI agents
- Build something complex that benefits from parallel work
- Use project templates for common app types
- Check progress of a running swarm
- Configure swarm settings or custom agent roles
- View history of past swarm runs

## Available Commands

| Command | Description |
|---------|-------------|
| `/swarm [description]` | Launch a team to build something |
| `/swarm [plan.md]` | Launch from an existing plan file |
| `/swarm --template <name>` | Use a pre-built project template |
| `/swarm --list-templates` | Browse available templates |
| `/swarm-setup` | One-time setup — installs deps, configures settings |
| `/swarm-status` | Check progress of a running swarm |
| `/swarm-stop` | Instantly kill all agents and clean up |
| `/swarm-history` | View past swarm runs |
| `/swarm-history <number>` | View details of a specific past run |

## Available Templates

- `nextjs-saas` — Next.js SaaS with auth, payments, dashboard
- `react-native-app` — Cross-platform mobile app with Expo
- `python-api` — FastAPI REST API with PostgreSQL
- `chrome-extension` — Manifest V3 Chrome extension
- `fullstack-monorepo` — Turborepo with web + API + mobile

## Configuration

Create a `swarm.config.json` in your project root to customize:

```json
{
  "team": {
    "minAgents": 3,
    "maxAgents": 8,
    "preferredModel": {
      "architect": "opus",
      "researcher": "haiku",
      "default": "sonnet"
    }
  },
  "customRoles": {
    "ml-engineer": {
      "specialty": "ML pipelines, model training",
      "useWhen": "Project involves ML",
      "systemPrompt": "You are an ML engineer..."
    }
  },
  "notifications": { "sound": true, "desktop": true },
  "tmux": { "mainPanePercent": 50, "maxPanesPerRow": 3 }
}
```

Run `/swarm-setup` to generate a default config.

## Features

- **Auto-setup** — Installs tmux, configures settings, zero manual config
- **Smart composition** — Auto-selects agent roles based on project needs
- **15 built-in roles** + unlimited custom roles via config
- **5 project templates** — Skip planning for common app types
- **tmux pane layout** — Orchestrator left, agents tiled right
- **Pane shortcuts** — prefix+n/p/m/z for quick navigation
- **Status line** — Live progress in Claude Code's bottom bar
- **Agent logs** — Each agent writes to `.swarm/logs/`
- **Run history** — Past swarms saved to `.swarm/history/`
- **Sound + desktop notifications** — Know when your swarm finishes
- **Configurable models** — Use opus for architects, haiku for researchers

## tmux Pane Shortcuts

During a swarm (tmux prefix is usually `Ctrl+B`):
- `prefix + n` — Next agent pane
- `prefix + p` — Previous agent pane
- `prefix + m` — Jump to main orchestrator
- `prefix + z` — Zoom/unzoom current pane
