#!/usr/bin/env bash
# Claude Swarm — Notification Script
# Sends sound + desktop notifications on swarm events
#
# Usage: notify.sh <event> <message>
# Events: complete, error, agent-done

set -euo pipefail

EVENT="${1:-complete}"
MESSAGE="${2:-Swarm finished}"

# --- Sound Notification ---
play_sound() {
  case "$EVENT" in
    complete)
      # Success chime — three ascending tones
      if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS: use afplay with system sounds
        afplay /System/Library/Sounds/Glass.aiff 2>/dev/null &
      elif command -v paplay &>/dev/null; then
        # Linux with PulseAudio
        paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null &
      elif command -v aplay &>/dev/null; then
        # Linux with ALSA — generate a beep
        ( speaker-test -t sine -f 880 -l 1 2>/dev/null & SPKR=$!; sleep 0.2; kill $SPKR 2>/dev/null ) &
      else
        # Fallback: terminal bell
        printf '\a'
      fi
      ;;
    error)
      # Error sound
      if [[ "$OSTYPE" == "darwin"* ]]; then
        afplay /System/Library/Sounds/Basso.aiff 2>/dev/null &
      else
        printf '\a'
      fi
      ;;
    agent-done)
      # Subtle tick
      if [[ "$OSTYPE" == "darwin"* ]]; then
        afplay /System/Library/Sounds/Tink.aiff 2>/dev/null &
      else
        printf '\a'
      fi
      ;;
  esac
}

# --- Desktop Notification ---
send_notification() {
  local TITLE="Claude Swarm"

  if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS: osascript notification
    osascript -e "display notification \"$MESSAGE\" with title \"$TITLE\"" 2>/dev/null
  elif command -v notify-send &>/dev/null; then
    # Linux: libnotify
    local URGENCY="normal"
    [ "$EVENT" = "error" ] && URGENCY="critical"
    notify-send -u "$URGENCY" "$TITLE" "$MESSAGE" 2>/dev/null
  fi
}

# --- tmux Status Bar Flash (if in tmux) ---
flash_tmux() {
  if [ -n "${TMUX:-}" ]; then
    local COLOR="green"
    [ "$EVENT" = "error" ] && COLOR="red"

    # Briefly flash the status bar
    tmux set-option -g status-style "bg=$COLOR,fg=black" 2>/dev/null
    sleep 1.5
    tmux set-option -g status-style "" 2>/dev/null &
  fi
}

# --- Execute ---
play_sound
send_notification
flash_tmux

exit 0
