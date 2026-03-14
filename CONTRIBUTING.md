# Contributing to Claude Swarm

Thanks for your interest in contributing!

## Development Setup

1. Fork and clone the repo
2. Test locally with `claude --plugin-dir ./plugins/claude-swarm`
3. Open a tmux session and run `/swarm` to verify

## Making Changes

The plugin lives in `plugins/claude-swarm/`:

- **`commands/swarm.md`** — Main orchestrator command
- **`commands/swarm-stop.md`** — Kill switch command
- **`skills/swarm/SKILL.md`** — Auto-triggered skill for swarm-related questions

### Adding a New Agent Role

1. Add a row to the **Available Agent Roles** table in `commands/swarm.md`
2. Add a selection rule if the role has specific trigger conditions
3. Update the README

### Testing

```bash
# Test with the plugin loaded from local path
claude --plugin-dir ./plugins/claude-swarm

# Then inside Claude Code
/swarm build a small REST API
/swarm-stop
```

### Validating

```bash
claude plugin validate ./plugins/claude-swarm
```

## Pull Request Process

1. Create a feature branch from `main`
2. Make your changes
3. Update README and CHANGELOG
4. Submit a PR with a clear description
