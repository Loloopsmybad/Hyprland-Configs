#!/bin/bash
# Install Hyprland configs (widgets, hyprquickpaper, screen dim, dolphin theming)
# Run: bash install.sh

set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
QS_DIR="$HOME/.config/quickshell"
HYP_DIR="$HOME/.config/hypr"
CAEL_DIR="$HOME/.config/caelestia"

# --- detect what's installed ---
WIDGETS=false
if [ -d "$QS_DIR/liquidglass" ]; then
    WIDGETS=true
fi

QUICKPAPER=false
if [ -d "$QS_DIR/hyprquickpaper" ]; then
    QUICKPAPER=true
fi

DIM=false
if [ -x "$HYP_DIR/scripts/dim-screen.sh" ]; then
    DIM=true
fi

DOLPHIN=false
if [ -x "$HYP_DIR/scripts/dolphin-colors.sh" ]; then
    DOLPHIN=true
fi

echo "Hyprland Configs Installer"
echo ""

echo "Currently installed:"
echo "  1) liquidglass widgets   [ $([ "$WIDGETS" = true ] && echo installed || echo not installed) ]"
echo "  2) hyprquickpaper        [ $([ "$QUICKPAPER" = true ] && echo installed || echo not installed) ]"
echo "  3) screen dim mod        [ $([ "$DIM" = true ] && echo installed || echo not installed) ]"
echo "  4) dolphin theming       [ $([ "$DOLPHIN" = true ] && echo installed || echo not installed) ]"
echo ""

# --- prompt ---
while :; do
    read -rp "What do you want to install? (numbers, e.g. '1 2'; 'a' = all; Enter = cancel) > " choice
    if [ -z "$choice" ]; then
        echo "Nothing installed."
        exit 0
    fi
    if [ "$choice" = "a" ]; then
        sel="1 2 3 4"
    else
        sel="$(echo "$choice" | tr ',' ' ')"
    fi
    valid=1
    for c in $sel; do
        case "$c" in
            1 | 2 | 3 | 4) ;;
            *) valid=0 ;;
        esac
    done
    if [ "$valid" = 1 ]; then
        break
    fi
    echo "Invalid selection: pick 1, 2, 3, 4 (or 'a')."
done

# --- install ---
for c in $sel; do
    if [ "$c" = "1" ]; then
        echo ""
        echo "Installing liquidglass widgets..."
        mkdir -p "$QS_DIR/liquidglass"
        cp -r "$REPO_DIR/widgets" "$QS_DIR/liquidglass/"
        cp -r "$REPO_DIR/components" "$QS_DIR/liquidglass/"
        cp -r "$REPO_DIR/fonts" "$QS_DIR/liquidglass/"
        cp -r "$REPO_DIR/icons" "$QS_DIR/liquidglass/"
        cp "$REPO_DIR/shell.qml" "$QS_DIR/liquidglass/"
        echo "  Installed to $QS_DIR/liquidglass/"
    fi

    if [ "$c" = "2" ]; then
        echo ""
        echo "Installing hyprquickpaper..."
        mkdir -p "$QS_DIR/hyprquickpaper"
        cp -r "$REPO_DIR/hyprquickpaper/"* "$QS_DIR/hyprquickpaper/"
        chmod +x "$QS_DIR/hyprquickpaper/commands.sh" 2>/dev/null || true
        chmod +x "$QS_DIR/hyprquickpaper/cache.sh" 2>/dev/null || true
        chmod +x "$QS_DIR/hyprquickpaper/scripts/"*.sh 2>/dev/null || true
        echo "  Installed to $QS_DIR/hyprquickpaper/"
    fi

    if [ "$c" = "3" ]; then
        echo ""
        echo "Installing screen dim mod..."
        mkdir -p "$HYP_DIR/shaders" "$HYP_DIR/scripts"
        cp "$REPO_DIR/my_configs/hypr/shaders/dim.frag" "$HYP_DIR/shaders/"
        cp "$REPO_DIR/my_configs/hypr/scripts/dim-screen.sh" "$HYP_DIR/scripts/"
        cp "$REPO_DIR/my_configs/hypr/scripts/fade-brightness.sh" "$HYP_DIR/scripts/" 2>/dev/null || true
        chmod +x "$HYP_DIR/scripts/dim-screen.sh"
        echo "  Installed shader + scripts to $HYP_DIR/"
        echo ""
        echo "  Add to ~/.config/hypr/hypridle.conf for auto dim:"
        echo "    listener {"
        echo "        timeout = 45"
        echo "        on-timeout = $HYP_DIR/scripts/dim-screen.sh on"
        echo "        on-resume = $HYP_DIR/scripts/dim-screen.sh off auto"
        echo "    }"
        echo ""
        echo "  Add to ~/.config/hypr/hyprland/keybinds.lua for the manual toggle:"
        echo "    create_bind(\"SUPER + SHIFT + D\", hl.dsp.exec_cmd(\"$HYP_DIR/scripts/dim-screen.sh toggle\"))"
        echo ""
        echo "  Then: hyprctl reload && pkill hypridle; hypridle &"
    fi

    if [ "$c" = "4" ]; then
        echo ""
        echo "Installing dolphin theming..."
        mkdir -p "$HYP_DIR/scripts" "$CAEL_DIR/hooks"
        cp "$REPO_DIR/my_configs/hypr/scripts/dolphin-colors.sh" "$HYP_DIR/scripts/"
        chmod +x "$HYP_DIR/scripts/dolphin-colors.sh"
        cp "$REPO_DIR/my_configs/caelestia/hooks/theme-post.sh" "$CAEL_DIR/hooks/"
        chmod +x "$CAEL_DIR/hooks/theme-post.sh"

        # point the caelestia postHook at the chain (idempotent)
        python3 - <<'PYEOF'
import json
from pathlib import Path

path = Path.home() / ".config/caelestia/cli.json"
try:
    cfg = json.loads(path.read_text())
except (OSError, json.JSONDecodeError):
    cfg = {}
hook = str(Path.home() / ".config/caelestia/hooks/theme-post.sh")
theme = cfg.setdefault("theme", {})
theme["postHook"] = f"bash {hook}"
cfg["theme"] = theme
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(cfg, indent=2))
print("  [ok] postHook -> theme-post.sh in", path)
PYEOF

        # generate colours now if the CLI already has a scheme
        if command -v caelestia >/dev/null 2>&1 && [ -f "$CAEL_DIR/cli.json" ]; then
            bash "$HYP_DIR/scripts/dolphin-colors.sh" || true
        fi

        echo "  Requires the qtengine Qt theme plugin (yay -S qtengine) and"
        echo "  QT_QPA_PLATFORMTHEME=qtengine in your Hyprland env."
        echo "  Restart Dolphin (or any KDE app) to pick up the colours."
    fi
done

echo ""
echo "Done! Start the shells with:"
echo "  qs -c liquidglass -d &"
echo "  qs -c hyprquickpaper -d &"
echo ""
echo "Or add to ~/.config/hypr/hyprland/execs.lua for auto-start."
