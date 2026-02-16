#!/usr/bin/env bash
set -e

# Resolve script directory (robust, even if called via symlink)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"



NAS_DIR="$HOME/.nas"
CONF_SRC="$SCRIPT_DIR/dotfiles/nas-fileshare.conf"
CONF_DST="$HOME/.nas-fileshare.conf"

PLIST_SRC="$SCRIPT_DIR/com.amabok.nas-mount.plist"
PLIST_DST="$HOME/Library/LaunchAgents/com.amabok.nas-mount.plist"

UTILS_SRC="$SCRIPT_DIR/nas-fileshare.sh"
AGENT_SRC="$SCRIPT_DIR/nas-launch-agent.sh"

detect_shell_rc() {
  case "$(basename "$SHELL")" in
    zsh) echo "$HOME/.zprofile" ;;
    bash)
      [[ -f "$HOME/.bash_profile" ]] && echo "$HOME/.bash_profile" || echo "$HOME/.bashrc"
      ;;
    *) echo "$HOME/.profile" ;;
  esac
}

echo "▶ Installing NAS fileshare utilities…"

mkdir -p "$NAS_DIR"
mkdir -p "$HOME/Library/LaunchAgents"

cp "$UTILS_SRC" "$NAS_DIR/"
cp "$AGENT_SRC" "$NAS_DIR/"
cp "$PLIST_SRC" "$PLIST_DST"

chmod +x "$NAS_DIR/"*.sh

if [[ ! -f "$CONF_DST" ]]; then
  cp "$CONF_SRC" "$CONF_DST"
  echo "✓ Installed config at ~/.nas-fileshare.conf"
else
  echo "ℹ️  Config already exists, not overwriting"
fi

RC_FILE="$(detect_shell_rc)"
SOURCE_LINE='[ -f "$HOME/.nas/nas-fileshare.sh" ] && source "$HOME/.nas/nas-fileshare.sh"'
AGENT_LINE='[ -f "$HOME/.nas/nas-launch-agent.sh" ] && source "$HOME/.nas/nas-launch-agent.sh"'

touch "$RC_FILE"

append_if_missing() {
  local line="$1"
  grep -Fq "$line" "$RC_FILE" || echo "$line" >> "$RC_FILE"
}

append_if_missing ""
append_if_missing "# NAS fileshare utilities"
append_if_missing "$SOURCE_LINE"
append_if_missing "$AGENT_LINE"

echo "✓ Shell integration added to $RC_FILE"

cat <<EOF

Setup complete 🎉

Next steps:
1. Edit ~/.nas-fileshare.conf
2. Open a new terminal or run:
     source "$RC_FILE"

Available commands:
  mount_nas
  unmount_nas
  nas_agent_start
  nas_agent_stop
  nas_agent_status

EOF
