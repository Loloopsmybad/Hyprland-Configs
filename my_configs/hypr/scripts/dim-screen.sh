#!/bin/bash
# Screen dim control via Hyprland's screen_shader overlay.
# Used both by the Super+Shift+D keybind (toggle) and by hypridle (auto dim):
#
#   dim-screen.sh on       silently apply the dim (hypridle on-timeout)
#   dim-screen.sh off      silently clear it   (hypridle on-resume)
#   dim-screen.sh toggle   toggle with notification (keybind)
#
# State file records who dimmed: "auto" (hypridle) or "manual" (keybind).
# Activity only clears an "auto" dim, so a manual dim survives idle resumes.
#
# NOTE: `hyprctl keyword` is broken on Hyprland 0.57's Lua config mode
# ("unknown request"), so the shader is set through the Lua API with
# `hyprctl eval`. Edit DIM in dim.frag to change the dim level.

SHADER="$HOME/.config/hypr/shaders/dim.frag"
STATE="${XDG_RUNTIME_DIR:-/tmp}/hypr-screen-dim"

apply() {
    hyprctl eval "hl.config({decoration = {screen_shader = '$SHADER'}})" >/dev/null
    [ -f "$STATE" ] || echo "$1" > "$STATE"
}

clear() {
    hyprctl eval 'hl.config({decoration = {screen_shader = ""}})' >/dev/null
    rm -f "$STATE"
}

case "${1:-}" in
    on)
        apply auto
        ;;
    off)
        # hypridle resume: only clear a dim that hypridle itself started
        if [ -f "$STATE" ] && [ "$(cat "$STATE")" = "auto" ]; then
            clear
        fi
        ;;
    toggle)
        if [ -f "$STATE" ]; then
            clear
            notify-send -u low -i display-brightness-symbolic "Screen dim" "Off"
        else
            apply manual
            notify-send -u low -i display-brightness-symbolic "Screen dim" "On"
        fi
        ;;
    *)
        echo "usage: ${0##*/} on|off|toggle" >&2
        exit 1
        ;;
esac
