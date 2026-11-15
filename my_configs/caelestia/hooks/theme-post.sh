#!/bin/bash
# Caelestia postHook chain - runs after every `caelestia scheme set`.
#
# cli.json points here:
#   "postHook": "bash <home>/.config/caelestia/hooks/theme-post.sh"
#
# Add or remove hooks below; keep each one fast so scheme switches stay snappy.

hooks_dir="$HOME/.config/caelestia/hooks"

# Foot terminal theme - runs only if you (re)add the hook script
[ -f "$hooks_dir/foot-theme.sh" ] && bash "$hooks_dir/foot-theme.sh"

# KDE apps (Dolphin, Kate, ...) follow the scheme
bash "$HOME/.config/hypr/scripts/dolphin-colors.sh" || true
