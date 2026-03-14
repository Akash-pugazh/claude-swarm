---
description: One-time setup for Claude Swarm — configures all required settings, permissions, and dependencies
allowed-tools: [Bash, Read, Write, Edit, AskUserQuestion]
---

# /swarm-setup — First-Time Configuration

You are the **swarm setup assistant**. Your job is to configure everything a user needs to run `/swarm` successfully. This is a one-time setup that handles settings, permissions, dependencies, and environment configuration.

Run through ALL steps below. Be helpful and explain what each step does. If something is already configured, skip it and note that it's already done.

---

## Step 1: Detect Environment

```bash
OS="$(uname -s)"
ARCH="$(uname -m)"
echo "OS: $OS ($ARCH)"
echo "Shell: $SHELL"
echo "Terminal: ${TERM_PROGRAM:-unknown}"
echo "TMUX: ${TMUX:+active}"
echo "Claude Code: $(claude --version 2>/dev/null || echo 'not found')"
```

Report the environment to the user.

---

## Step 2: Configure Claude Code Settings

Read `~/.claude/settings.json` and ensure ALL of these are set. Merge with existing settings — never overwrite what's already there.

### 2.1 Enable Agent Teams (required)

The `env` section must include the experimental agent teams flag:
```json
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
```

### 2.2 Set Teammate Mode to tmux (required for pane layout)

```json
{
  "teammateMode": "tmux"
}
```

### 2.3 Add Swarm Permissions (recommended)

Add these to `permissions.allow` so swarm commands don't trigger constant permission prompts. These are the minimum permissions swarm needs:

```json
{
  "permissions": {
    "allow": [
      "Bash(tmux:*)",
      "Bash(kill:*)",
      "Bash(ps aux:*)",
      "Bash(command -v:*)",
      "Bash(brew install:*)",
      "Bash(echo $TMUX:*)",
      "Bash(uname:*)",
      "Bash(sleep:*)",
      "Bash(rm -rf ~/.claude/teams:*)",
      "Bash(rm -rf ~/.claude/tasks:*)",
      "Bash(npx:*)",
      "Bash(npm:*)",
      "Bash(node:*)",
      "Bash(git:*)",
      "Bash(mkdir:*)",
      "Bash(ls:*)",
      "Bash(cat:*)",
      "Bash(chmod:*)"
    ]
  }
}
```

**Important**: Merge these into the existing `permissions.allow` array — do not replace it. Deduplicate entries.

### 2.4 Enable the Plugin

Ensure the plugin is enabled:
```json
{
  "enabledPlugins": {
    "claude-swarm@claude-swarm": true
  }
}
```

### 2.5 Configure Status Line (recommended)

Set up the status line to show swarm progress in the Claude Code bottom bar. Find the statusline script path:

```bash
STATUSLINE_SCRIPT=$(find ~/.claude/plugins -path "*/claude-swarm/scripts/statusline.sh" 2>/dev/null | head -1)
echo "$STATUSLINE_SCRIPT"
```

If found, check if the user already has a custom statusLine config. If they do, ask before overwriting. If not, set:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash {STATUSLINE_SCRIPT_PATH}"
  }
}
```

This shows `[Swarm: 3/6 tasks | 4 agents active]` in the status bar during swarm runs. When no swarm is active, it shows nothing.

### 2.6 Create Default Config File

If the project directory doesn't have a `swarm.config.json`, offer to create one from the default template:

```bash
PLUGIN_DIR=$(find ~/.claude/plugins -path "*/claude-swarm/swarm.config.default.json" 2>/dev/null | head -1)
if [ -n "$PLUGIN_DIR" ]; then
  echo "Default config template found at: $PLUGIN_DIR"
fi
```

Ask the user: "Would you like me to create a `swarm.config.json` in your project? This lets you customize team size, agent roles, models, notifications, and more."

If yes, copy the default config to the project root.

After modifying `~/.claude/settings.json`, show the user a summary of what was changed.

---

## Step 3: Install System Dependencies

### 3.1 Package Manager

**macOS**:
- Check for Homebrew: `command -v brew`
- If missing, ask user: "Homebrew is the easiest way to install dependencies on macOS. Install it?"
- If yes: `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`

**Linux**: Detect package manager (apt/dnf/yum/pacman/apk). No action needed.

### 3.2 tmux

- Check: `command -v tmux`
- If missing, install:
  - macOS: `brew install tmux`
  - Debian/Ubuntu: `sudo apt-get update && sudo apt-get install -y tmux`
  - Fedora: `sudo dnf install -y tmux`
  - Arch: `sudo pacman -S --noconfirm tmux`
  - Alpine: `sudo apk add tmux`
- Verify: `tmux -V`

### 3.3 Node.js (for project scaffolding)

- Check: `command -v node`
- If missing:
  - macOS: `brew install node`
  - Linux: recommend nvm or distro package
- Verify: `node --version` (should be 18+)

### 3.4 Git

- Check: `command -v git`
- If missing:
  - macOS: `xcode-select --install` or `brew install git`
  - Linux: install via package manager
- Verify: `git --version`

---

## Step 4: Create Global CLAUDE.md (if empty or missing)

Check `~/.claude/CLAUDE.md`. If it doesn't exist or is empty, offer to create it with swarm-friendly defaults:

```markdown
# Global Claude Configuration

## Swarm Settings
- When using /swarm, prefer `auto` mode for agents to minimize permission prompts
- Default team sizes: 3-6 agents for most projects, up to 10 for large ones
- Always compile a summary document when swarm completes

## Preferences
- Use tmux for agent pane layout
- Auto-install missing dependencies when possible
```

If it already has content, do NOT overwrite. Instead, offer to append the swarm section.

---

## Step 5: Verify Everything

Run a quick verification:

```bash
echo "╔══════════════════════════════════════╗"
echo "║   Claude Swarm — Setup Verification  ║"
echo "╠══════════════════════════════════════╣"
echo "║                                      ║"

# Claude Code
printf "║  Claude Code:    "
claude --version 2>/dev/null | tr -d '\n' && printf "  ✅\n" || printf "MISSING  ❌\n"

# tmux
printf "║  tmux:           "
tmux -V 2>/dev/null | tr -d '\n' && printf "    ✅\n" || printf "MISSING        ❌\n"

# Node.js
printf "║  Node.js:        "
node --version 2>/dev/null | tr -d '\n' && printf "      ✅\n" || printf "MISSING        ❌\n"

# Git
printf "║  Git:            "
git --version 2>/dev/null | tr -d '\n' && printf " ✅\n" || printf "MISSING        ❌\n"

echo "║                                      ║"

# Settings
printf "║  Agent Teams:    "
grep -q "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS" ~/.claude/settings.json 2>/dev/null && printf "Enabled        ✅\n" || printf "NOT SET        ❌\n"

printf "║  Teammate Mode:  "
grep -q '"teammateMode"' ~/.claude/settings.json 2>/dev/null && printf "tmux           ✅\n" || printf "NOT SET        ❌\n"

printf "║  Status Line:    "
grep -q "statusline" ~/.claude/settings.json 2>/dev/null && printf "Configured     ✅\n" || printf "NOT SET        ⚠️\n"

printf "║  Permissions:    "
grep -q "tmux" ~/.claude/settings.json 2>/dev/null && printf "Set            ✅\n" || printf "NOT SET        ⚠️\n"

printf "║  Plugin:         "
grep -q "claude-swarm" ~/.claude/settings.json 2>/dev/null && printf "Enabled        ✅\n" || printf "NOT SET        ❌\n"

echo "║                                      ║"

# Environment
printf "║  In tmux:        "
[ -n "$TMUX" ] && printf "YES            ✅\n" || printf "NO             ⚠️\n"

printf "║  Config file:    "
[ -f "./swarm.config.json" ] && printf "Found          ✅\n" || printf "Not found      ⚠️\n"

echo "║                                      ║"
echo "╚══════════════════════════════════════╝"
```

---

## Step 6: Report

Print a clear summary to the user:

```
Setup Complete!

  ✅ Installed:     [list what was installed]
  ✅ Configured:    [list what was changed in settings.json]
  ✅ Already OK:    [list what was already configured]
  ⚠️  Optional:     [list anything skipped but recommended]

Available commands:
  /swarm                    Launch a new agent team
  /swarm --template <name>  Use a project template
  /swarm --list-templates   Browse available templates
  /swarm-status             Check swarm progress
  /swarm-stop               Kill all agents instantly
  /swarm-history            View past swarm runs

Next steps:
  1. Start a tmux session:    tmux new -s swarm
  2. Launch Claude Code:      claude
  3. Run your first swarm:    /swarm build a todo app
  4. Or use a template:       /swarm --template nextjs-saas
```

---

## Rules

1. **Never overwrite** existing settings — always merge
2. **Always ask** before installing system packages (Homebrew, tmux, etc.)
3. **Skip silently** if something is already configured
4. **Be clear** about what changed and what was skipped
5. **Verify** at the end so the user knows their setup is good
