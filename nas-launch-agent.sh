#!/usr/bin/env bash
#
# NAS LaunchAgent helpers
#

PLIST="$HOME/Library/LaunchAgents/com.amabok.nas-mount.plist"
LABEL="com.amabok.nas-mount"

nas_agent_start() {
  if launchctl list | grep -q "$LABEL"; then
    echo "✓ NAS launch agent already running"
    return 0
  fi

  launchctl load "$PLIST"
  echo "▶ NAS launch agent started"
}

nas_agent_stop() {
  if launchctl list | grep -q "$LABEL"; then
    launchctl unload "$PLIST"
    echo "■ NAS launch agent stopped"
  else
    echo "ℹ️ NAS launch agent not running"
  fi
}

nas_agent_status() {
  if launchctl list | grep -q "$LABEL"; then
    echo "🟢 NAS launch agent running"
  else
    echo "⚪ NAS launch agent stopped"
  fi
}
