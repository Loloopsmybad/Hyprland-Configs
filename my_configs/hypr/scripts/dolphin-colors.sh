#!/bin/bash
# Make KDE apps (Dolphin, Kate, Ark, ...) follow the active Caelestia scheme
# immediately - no close-and-reopen needed.
#
# Wired into the Caelestia postHook so it runs after every `caelestia scheme set`.
# Safe to run manually at any time.

set -euo pipefail

QT_COLORS="$HOME/.config/qtengine/caelestia.colors"
SCHEMES_DIR="$HOME/.local/share/color-schemes"
SCHEME="Caelestia"

if [ ! -f "$QT_COLORS" ]; then
    echo "dolphin-colors: $QT_COLORS not found - install qtengine and run 'caelestia scheme set' once first" >&2
    exit 1
fi

# 1. Expose the qtengine KColorScheme under the standard KDE name.
mkdir -p "$SCHEMES_DIR"
ln -sfn "$QT_COLORS" "$SCHEMES_DIR/$SCHEME.colors"

# 2. Guard against unreadable file/folder labels. Dolphin takes icon-view text
#    colours from [Colors:View]. If Caelestia's generated contrast happens to
#    be too low for a scheme, replace it with a guaranteed readable value.
python3 - "$QT_COLORS" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()


def lum(hex_colour):
    h = hex_colour.strip().lstrip("#")
    if len(h) < 6:
        return None
    rgb = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def get(section, key):
    m = re.search(rf"\[{re.escape(section)}\][^\[]*?^{re.escape(key)}=(\S+)", text, re.M)
    return m.group(1) if m else None


def set_in_view(key, value):
    global text
    text, n = re.subn(rf"(\[Colors:View\][^\[]*?^{re.escape(key)})=.*$", rf"\1={value}", text, count=1, flags=re.M)
    return n > 0


changed = False

bg = lum(get("Colors:View", "BackgroundNormal") or "")
fg = lum(get("Colors:View", "ForegroundNormal") or "")
if bg is not None and fg is not None and abs(bg - fg) < 0.25:
    readable = "#e4e4ef" if bg < 0.5 else "#1c1b19"
    changed |= set_in_view("ForegroundNormal", readable)
    changed |= set_in_view("ForegroundActive", readable)

# Dolphin draws file/folder labels with the "inactive" foreground when a view
# is not focused. Caelestia's Qt template uses $outline there, which is a
# near-black grey in dark schemes and a near-white grey in light schemes -
# invisible on both. Use onSurfaceVariant instead (light in dark mode, dark
# in light mode) so labels stay readable in every scheme and both modes.
muted = get("Colors:Complementary", "ForegroundNormal")
if muted:
    for section in ("Colors:View", "Colors:Window", "Colors:Button", "Colors:Header", "Colors:Tooltip"):
        text, n = re.subn(
            rf"(\[{re.escape(section)}\][^\[]*?^ForegroundInactive)=.*$",
            rf"\1={muted}",
            text,
            count=1,
            flags=re.M,
        )
        changed |= n > 0

# Caelestia's Qt template omits [Colors:View][Inactive] completely, so KDE
# falls back to a hardcoded dark grey for icon-view labels (file/folder names)
# whenever the view is inactive. Define the group explicitly with readable
# values so labels follow the scheme in both active and inactive windows.
view_keys = (
    "BackgroundAlternate",
    "BackgroundNormal",
    "DecorationFocus",
    "DecorationHover",
    "ForegroundLink",
    "ForegroundNegative",
    "ForegroundNeutral",
    "ForegroundPositive",
    "ForegroundVisited",
)
inactive = ["[Colors:View][Inactive]"]
inactive += [f"{key}={get('Colors:View', key)}" for key in view_keys]
label = get("Colors:View", "ForegroundNormal") or muted or "#e4e4ef"
inactive += [f"ForegroundActive={label}"]
inactive += [f"ForegroundInactive={muted or '#95a99f'}"]
inactive += [f"ForegroundNormal={label}"]

text = re.sub(r"\[Colors:View\]\[Inactive\].*?(?=\n\[|\Z)", "", text, count=1, flags=re.S)
text = text.rstrip() + "\n\n" + "\n".join(inactive) + "\n"
changed = True

if changed:
    path.write_text(text)
PY

# 3. Force KDE to re-read the .colors file. plasma-apply-colorscheme skips a
#    scheme that is already "current", so hop through a neutral one to force
#    a full palette refresh (this also updates kdeglobals + ColorSchemeHash).
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    current=$(kreadconfig6 --file kdeglobals --group KDE --key ColorScheme 2>/dev/null || true)
    if [ "$current" = "$SCHEME" ]; then
        plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
    fi
    plasma-apply-colorscheme "$SCHEME" >/dev/null 2>&1 || true
fi

if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group KDE --key ColorScheme "$SCHEME"
elif command -v kwriteconfig5 >/dev/null 2>&1; then
    kwriteconfig5 --file kdeglobals --group KDE --key ColorScheme "$SCHEME"
fi

# 4. Running KDE apps have no cross-app palette notification outside Plasma.
#    Restart open Dolphin windows so the new palette is visible right away.
#    Remember each window's folder *and workspace*, then put it back exactly
#    where it was instead of dragging it to the current workspace.
if pgrep -x dolphin >/dev/null 2>&1; then
    mapfile -t folders < <(
        hyprctl clients -j 2>/dev/null | python3 -c '
import json
import sys

try:
    clients = json.load(sys.stdin)
except (ValueError, OSError):
    sys.exit()

seen = set()
for client in clients:
    if "dolphin" not in client.get("class", "").lower():
        continue
    title = client.get("title", "")
    path = title.rsplit(" — Dolphin", 1)[0].strip()
    workspace = (client.get("workspace") or {}).get("name", "")
    if not path.startswith("/") or not workspace:
        continue
    key = (path, workspace)
    if key in seen:
        continue
    seen.add(key)
    print(f"{path}\t{workspace}")
'
    )

    mapfile -t old_addresses < <(
        hyprctl clients -j 2>/dev/null | python3 -c '
import json
import sys

try:
    clients = json.load(sys.stdin)
except (ValueError, OSError):
    sys.exit()

for client in clients:
    if "dolphin" in client.get("class", "").lower():
        print(client.get("address", ""))
'
    )

    pkill -x dolphin || true
    sleep 0.3

    if [ "${#folders[@]}" -gt 0 ]; then
        for entry in "${folders[@]}"; do
            folder=${entry%%$'\t'*}
            workspace=${entry#*$'\t'}
            setsid "$HOME/.config/hypr/scripts/dolphin-launch.sh" "$folder" >/dev/null 2>&1 < /dev/null &
            sleep 0.5

            new_address=$(
                OLD_ADDRS="$(IFS=,; echo "${old_addresses[*]}")" hyprctl clients -j 2>/dev/null | python3 -c '
import json
import os
import sys

old = set(filter(None, os.environ.get("OLD_ADDRS", "").split(",")))
try:
    clients = json.load(sys.stdin)
except (ValueError, OSError):
    sys.exit()

for client in clients:
    if "dolphin" in client.get("class", "").lower() and client.get("address", "") not in old:
        print(client.get("address", ""))
        break
'
            )
            if [ -n "$new_address" ]; then
                hyprctl dispatch "hl.dsp.window.move({ workspace = '$workspace', window = 'address:$new_address' })" >/dev/null 2>&1 || true
                old_addresses+=("$new_address")
            fi
        done
    else
        setsid "$HOME/.config/hypr/scripts/dolphin-launch.sh" >/dev/null 2>&1 < /dev/null &
    fi
    disown 2>/dev/null || true
fi

echo "dolphin-colors: KDE apps now use '$SCHEME' (live)"
