#!/bin/bash
# Make KDE apps (Dolphin, Kate, Ark, ...) follow the active Caelestia scheme.
#
# `caelestia scheme set` already regenerates a complete KColorScheme file at
# ~/.config/qtengine/caelestia.colors (needs the qtengine plugin, see
# https://aur.archlinux.org/packages/qtengine). This script exposes that file
# to the standard KDE colour system so every KDE app picks it up at startup:
#
#   1. symlink ~/.local/share/color-schemes/Caelestia.colors -> the qtengine file
#   2. register "Caelestia" as the colour scheme in kdeglobals
#   3. best-effort live-reload notice for already-running KDE apps
#
# It is wired into the caelestia postHook (theme-post.sh) so it re-runs on
# every `caelestia scheme set`. Safe to run manually any time; fully idempotent.

set -euo pipefail

QT_COLORS="$HOME/.config/qtengine/caelestia.colors"
SCHEMES_DIR="$HOME/.local/share/color-schemes"
SCHEME="Caelestia"

if [ ! -f "$QT_COLORS" ]; then
    echo "dolphin-colors: $QT_COLORS not found - install qtengine and run 'caelestia scheme set' once first" >&2
    exit 1
fi

# 1. Expose the qtengine KColorScheme under the standard name
mkdir -p "$SCHEMES_DIR"
ln -sfn "$QT_COLORS" "$SCHEMES_DIR/$SCHEME.colors"

# 2. Point KDE at it (KColorScheme is read at app start)
if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group KDE --key ColorScheme "$SCHEME"
elif command -v kwriteconfig5 >/dev/null 2>&1; then
    kwriteconfig5 --file kdeglobals --group KDE --key ColorScheme "$SCHEME"
fi

# 3. Nudge running KDE apps so most of them repaint without a restart.
#    Harmless no-op on systems without plasma libs.
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    plasma-apply-colorscheme "$SCHEME" >/dev/null 2>&1 || true
fi

echo "dolphin-colors: KDE apps now use the '$SCHEME' colour scheme (restart an app if it still looks old)"
