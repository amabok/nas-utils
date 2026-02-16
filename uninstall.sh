#!/usr/bin/env bash

PLIST="$HOME/Library/LaunchAgents/com.amabok.nas-mount.plist"

echo "▶ Uninstalling NAS fileshare utilities…"

launchctl unload "$PLIST" 2>/dev/null || true
rm -f "$PLIST"
rm -rf "$HOME/.nas"

echo "ℹ️  Remove the NAS source lines from your shell config manually if desired:"
echo "   ~/.zprofile, ~/.bash_profile, ~/.bashrc, or ~/.profile"

echo "✓ Uninstall complete"
