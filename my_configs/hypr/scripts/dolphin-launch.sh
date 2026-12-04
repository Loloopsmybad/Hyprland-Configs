#!/bin/bash
# Launch Dolphin with the stylesheet that fixes unreadable icon-view labels.
exec dolphin -stylesheet "$HOME/.config/hypr/scripts/dolphin-view.qss" --new-window "$@"
