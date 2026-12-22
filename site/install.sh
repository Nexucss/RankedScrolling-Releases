#!/usr/bin/env bash
# Ranked Scrolling: one-command Linux installer, served by the website.
#
#   curl -fsSL <site>/install.sh | bash -s <site>
#
# Downloads the app from <site>/downloads, installs it for the current user
# (~/.local/share/ranked-scrolling, application menu, desktop shortcut) and starts it.
# No root needed. Run it again to update.
set -euo pipefail

SITE="${1:-${RS_SITE:-}}"
SITE="${SITE%/}"
if [[ -z "$SITE" ]]; then
    echo "Usage: curl -fsSL <site>/install.sh | bash -s <site>" >&2
    exit 1
fi

say()  { printf '\033[1;35m▸\033[0m %s\n' "$*"; }
fail() { printf '\033[1;31m✕\033[0m %s\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == Linux ]] || fail "This installer is for Linux."
[[ "$(uname -m)" == x86_64 ]] || fail "Ranked Scrolling needs a 64-bit (x86_64) PC."
command -v curl >/dev/null || fail "curl is missing."
command -v tar >/dev/null || fail "tar is missing."

say "Looking for the latest version on $SITE…"
INFO="$(curl -fsSL "$SITE/downloads/version.json")" || fail "Could not reach $SITE"
FILE="$(printf '%s' "$INFO" | tr -d '\n' | sed -nE 's/.*"linux"[^}]*"file"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')"
VERSION="$(printf '%s' "$INFO" | tr -d '\n' | sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')"
[[ -n "$FILE" ]] || fail "No Linux version is available on this site."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

say "Downloading Ranked Scrolling $VERSION…"
curl -fL --progress-bar "$SITE/downloads/$FILE" -o "$TMP/app.tar.gz" || fail "Download failed."

say "Installing…"
tar xzf "$TMP/app.tar.gz" -C "$TMP"
DIR="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -1)"
bash "$DIR/install.sh" >/dev/null

APP="${XDG_DATA_HOME:-$HOME/.local/share}/ranked-scrolling/bin/RankedScrolling"
printf '\033[1;32m✓\033[0m Ranked Scrolling %s is installed: it is on your desktop and in your app menu.\n' "$VERSION"

# Start it (detached from this terminal) when a graphical session is available.
if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    say "Starting Ranked Scrolling…"
    (setsid "$APP" >/dev/null 2>&1 &)
fi
