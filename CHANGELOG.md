# Changelog

All notable changes to Claude Swarm will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-03-14

### Added

**Commands:**
- `/swarm` — Multi-agent team orchestrator with planning, team composition, task management, and summary compilation
- `/swarm-stop` — Instant kill switch for all running agents with tmux pane cleanup
- `/swarm-setup` — One-time guided setup that configures settings, installs dependencies, sets up status line, and generates default config
- `/swarm-status` — Live progress dashboard showing task completion, agent states, and elapsed time
- `/swarm-history` — View past swarm runs with summary and detail views

**Templates:**
- `nextjs-saas` — Next.js SaaS with auth, Stripe payments, dashboard
- `react-native-app` — Expo-based cross-platform mobile app
- `python-api` — FastAPI REST API with PostgreSQL and Docker
- `chrome-extension` — Manifest V3 Chrome extension
- `fullstack-monorepo` — Turborepo with web + API + mobile

**Agent Roles:**
- 15 built-in roles: architect, researcher, senior-fullstack-engineer, frontend-engineer, backend-engineer, firmware-developer, devops-engineer, test-lead, code-reviewer, tech-writer, security-auditor, performance-engineer, iot-specialist, embedded-systems-engineer, cloud-architect
- Custom agent roles via `swarm.config.json` with full system prompts

**tmux Integration:**
- Smart pane layout: orchestrator left, agents tiled right in rows of 2-3
- Keyboard shortcuts: prefix+n (next), prefix+p (prev), prefix+m (main), prefix+z (zoom)
- Configurable pane width and max panes per row
- Pane border labels showing agent names

**Observability:**
- Live status line in Claude Code bottom bar: `[Swarm: 3/6 tasks | 4 agents]`
- Agent logs written to `.swarm/logs/{agent-name}.md`
- Run history saved to `.swarm/history/` with full metadata
- Crash detection in `/swarm-status` (cross-references processes with team config)

**Notifications:**
- Sound notifications on completion/error (macOS + Linux)
- Desktop notifications via Notification Center (macOS) and libnotify (Linux)
- tmux status bar flash (green=success, red=error)
- Terminal bell fallback

**Configuration:**
- `swarm.config.json` for per-project customization
- Model overrides per role (opus/sonnet/haiku)
- Team size limits, default/excluded roles
- Notification preferences
- Status line format customization

**Infrastructure:**
- Auto-detection and installation of dependencies (tmux, Homebrew, Node.js, Git)
- Cross-platform support: macOS, Debian/Ubuntu, Fedora, Arch, Alpine
- Proper Claude Code plugin format with marketplace manifest
- Auto-skill that triggers on multi-agent related queries
