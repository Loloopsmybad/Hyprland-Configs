#!/bin/bash
# Open Caelestia's wallpaper switcher (the launcher's ">wallpaper " mode)

set -euo pipefail

is_open() {
    [ "$(qs -c caelestia ipc call drawers isOpen launcher 2>/dev/null)" = "1" ]
}

if ! is_open; then
    qs -c caelestia ipc call drawers toggle launcher 2>/dev/null || true
    sleep 0.4
fi

if is_open; then
    wtype '>wallpaper '
else
    notify-send -u low -i dialog-warning "Wallpaper" "Could not open the Caelestia launcher" 2>/dev/null || true
fi
