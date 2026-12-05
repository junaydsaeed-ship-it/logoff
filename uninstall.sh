#!/bin/bash
# Removes Log Off from this Mac.
# Use: curl -fsSL https://raw.githubusercontent.com/junaydsaeed-ship-it/logoff/main/uninstall.sh | bash
main() {
  set -euo pipefail
  local DEST="$HOME/Applications/Log Off.app"
  local LABEL="com.jay.logoff"
  [ -d "$DEST" ] || [ -d "/Applications/Log Off.app" ] || { echo "Log Off isn't installed."; exit 0; }
  [ -d "$DEST" ] || DEST="/Applications/Log Off.app"

  # No uninstalling your way out of a lock.
  if ! "$DEST/Contents/MacOS/LogOff" --can-change >/dev/null 2>&1; then
    printf '\033[31m✗ Log Off is locked, or bedtime is less than an hour away. Try again after you wake up.\033[0m\n' >&2
    exit 1
  fi

  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
  pkill -x LogOff 2>/dev/null || true
  rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
  rm -rf "$DEST"
  printf '\033[32m✓ Log Off is removed.\033[0m\n'
}
main "$@"
