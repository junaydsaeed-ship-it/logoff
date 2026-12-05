#!/bin/bash
# Installs Log Off: locks your Mac at bedtime, opens it when you wake up.
# Use: curl -fsSL https://raw.githubusercontent.com/junaydsaeed-ship-it/logoff/main/install.sh | bash
main() {
  set -euo pipefail
  local FEED="${LOGOFF_FEED:-https://raw.githubusercontent.com/junaydsaeed-ship-it/logoff/main/version.json}"
  local DIR="$HOME/Applications"
  local DEST="$DIR/Log Off.app"
  local LABEL="com.jay.logoff"

  say()  { printf '%s\n' "$1"; }
  fail() { printf '\n\033[31m✗ %s\033[0m\n' "$1" >&2; exit 1; }

  [ "$(uname -s)" = "Darwin" ] || fail "Log Off only works on a Mac."
  local major; major="$(sw_vers -productVersion | cut -d. -f1)"
  [ "$major" -ge 14 ] || fail "Log Off needs macOS 14 (Sonoma) or newer. This Mac has $(sw_vers -productVersion)."

  local tmp; tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT

  curl -fsSL "$FEED" -o "$tmp/version.json" || fail "Couldn't reach the download page. Are you online?"
  local ver url sha
  ver="$(plutil -extract version raw -o - "$tmp/version.json")"
  url="$(plutil -extract url raw -o - "$tmp/version.json")"
  sha="$(plutil -extract sha256 raw -o - "$tmp/version.json")"

  say "Downloading Log Off $ver…"
  curl -fsSL "$url" -o "$tmp/LogOff.zip" || fail "The download didn't work. Try again in a minute."
  [ "$(shasum -a 256 "$tmp/LogOff.zip" | cut -d' ' -f1)" = "$sha" ] || fail "The download looks broken. Try again in a minute."
  ditto -x -k "$tmp/LogOff.zip" "$tmp/app" || fail "Couldn't open the download."
  local NEW="$tmp/app/Log Off.app"
  [ -x "$NEW/Contents/MacOS/LogOff" ] || fail "The download looks broken. Try again in a minute."

  # No reinstalling your way out of a lock.
  if [ -d "$DEST" ] && ! "$NEW/Contents/MacOS/LogOff" --can-change >/dev/null 2>&1; then
    fail "Log Off is locked, or bedtime is less than an hour away. Try again after you wake up."
  fi

  say "Putting it in your Applications folder…"
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
  pkill -x LogOff 2>/dev/null || true
  sleep 1
  mkdir -p "$DIR"
  rm -rf "$DEST"
  ditto "$NEW" "$DEST"
  xattr -dr com.apple.quarantine "$DEST" 2>/dev/null || true

  open "$DEST"
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    pgrep -x LogOff >/dev/null && break
    sleep 1
  done
  pgrep -x LogOff >/dev/null || fail "It's installed, but didn't open. Open Log Off from your Applications folder."
  printf '\033[32m✓ Log Off is installed. Look for the sunrise icon in your menu bar.\033[0m\n'
}
main "$@"
