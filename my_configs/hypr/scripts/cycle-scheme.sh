#!/bin/bash
# Cycle through Caelestia colour schemes
# Usage: cycle-scheme.sh next|prev

set -euo pipefail

direction="${1:-next}"

mapfile -t schemes < <(caelestia scheme list -n)
current=$(caelestia scheme get -n)

count=${#schemes[@]}
if [ "$count" -eq 0 ]; then
    notify-send -u critical "Scheme" "No schemes available" 2>/dev/null || true
    exit 1
fi

index=-1
for i in "${!schemes[@]}"; do
    if [ "${schemes[$i]}" = "$current" ]; then
        index=$i
        break
    fi
done

if [ "$index" -lt 0 ]; then
    index=0
elif [ "$direction" = "prev" ]; then
    index=$(( (index - 1 + count) % count ))
else
    index=$(( (index + 1) % count ))
fi

new_scheme="${schemes[$index]}"
if caelestia scheme set -n "$new_scheme" --notify 2>/dev/null; then
    notify-send -u low -i preferences-desktop-color-symbolic "Theme" "$new_scheme" 2>/dev/null || true
fi
