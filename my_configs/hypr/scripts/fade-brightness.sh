#!/bin/bash
# Smoothly fade brightness between current level and a target percentage.
# Uses drift-corrected frame timing plus a smoothstep easing curve so the
# brightness ramps in small, evenly paced increments with no visible staircase.
#
# Usage: fade-brightness.sh <target_percent> [duration_seconds]
#        fade-brightness.sh restore [duration_seconds]

saved_file="${XDG_RUNTIME_DIR:-/tmp}/fade-brightness-saved"

max_brightness() {
    brightnessctl info 2>/dev/null | awk -F: '/Max brightness/ {gsub(/[^0-9]/, "", $2); print $2}'
}

current_raw() {
    brightnessctl get 2>/dev/null | tr -cd '0-9'
}

us_now() {
    local t=${EPOCHREALTIME/./}
    printf '%s' "${t:-0}"
}

is_uint() {
    [[ "$1" =~ ^[0-9]+$ ]]
}

# fade_to <goal_raw> <duration_seconds>
# Iterates as fast as the machine allows for exactly <duration_seconds>,
# deriving each value from elapsed time. This keeps the duration honest while
# still producing the finest step size the hardware path permits.
fade_to() {
    local goal_raw="$1"
    local duration="$2"

    local max start delta total_us t0_us elapsed t_num eased value last=""

    max="$(max_brightness)"
    start="$(current_raw)"
    is_uint "$max" && (( max > 0 )) || exit 1
    is_uint "$start" || exit 1

    (( goal_raw < 0 )) && goal_raw=0
    (( goal_raw > max )) && goal_raw=$max

    delta=$(( goal_raw - start ))
    (( delta == 0 )) && return 0

    total_us=$(( duration * 1000000 ))
    t0_us="$(us_now)"

    while :; do
        elapsed=$(( $(us_now) - t0_us ))
        (( elapsed >= total_us )) && break

        # smoothstep easing t*t*(3-2t) on t scaled by 100000; keeps the ramp
        # free of an abrupt start or stop
        t_num=$(( elapsed * 100000 / total_us ))
        eased=$(( t_num * t_num * (300000 - 2 * t_num) / 10000000000 ))

        value=$(( start + delta * eased / 100000 ))
        (( value < 0 )) && value=0
        (( value > max )) && value=$max

        if [[ "$value" != "$last" ]]; then
            last="$value"
            brightnessctl -s set "$value" >/dev/null 2>&1
        fi
    done

    brightnessctl -s set "$goal_raw" >/dev/null 2>&1
}

dim() {
    local target="${1:-10}"
    local duration="${2:-3}"

    is_uint "$target" || exit 1
    is_uint "$duration" && (( duration >= 1 )) || exit 1
    (( target >= 0 && target <= 100 )) || exit 1

    local max raw goal
    max="$(max_brightness)"
    raw="$(current_raw)"
    is_uint "$max" && (( max > 0 )) || exit 1
    is_uint "$raw" || exit 1

    printf '%s' "$raw" > "$saved_file"

    goal=$(( max * target / 100 ))
    (( goal < 0 )) && goal=0
    fade_to "$goal" "$duration"
}

restore() {
    local duration="${1:-3}"

    local saved
    saved="$(cat "$saved_file" 2>/dev/null)"
    if ! is_uint "$saved"; then
        brightnessctl -r >/dev/null 2>&1
        return 0
    fi
    rm -f "$saved_file"

    is_uint "$duration" && (( duration >= 1 )) || duration=3
    fade_to "$saved" "$duration"
}

case "${1:-}" in
    restore)
        shift
        restore "$@"
        ;;
    [0-9]*)
        dim "$@"
        ;;
    *)
        echo "usage: ${0##*/} <target_percent> [duration_seconds] | ${0##*/} restore [duration_seconds]" >&2
        exit 1
        ;;
esac