#!/bin/bash
# Toggle a full-screen software dim overlay via Hyprland's screen_shader.
# Pairs with ~/.config/hypr/shaders/dim.frag - edit DIM in the shader to
# change how dark the dimmed state is.
#
# NOTE: `hyprctl keyword` is currently broken on Hyprland 0.57's Lua config
# mode (returns "unknown request"), so the shader is set through the Lua API
# with `hyprctl eval`. Unlike fade-brightness.sh this does not touch hardware
# brightness, so it works on any monitor (including external ones).

SHADER="$HOME/.config/hypr/shaders/dim.frag"
STATE="${XDG_RUNTIME_DIR:-/tmp}/hypr-screen-dim"

if [ -f "$STATE" ]; then
    hyprctl eval 'hl.config({decoration = {screen_shader = ""}})' >/dev/null
    rm -f "$STATE"
    notify-send -u low -i display-brightness-symbolic "Screen dim" "Off"
else
    hyprctl eval "hl.config({decoration = {screen_shader = '$SHADER'}})" >/dev/null
    touch "$STATE"
    notify-send -u low -i display-brightness-symbolic "Screen dim" "On"
fi
