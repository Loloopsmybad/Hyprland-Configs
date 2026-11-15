<p align="center">
  <img src="https://img.shields.io/badge/Hyprland-88c0d0?style=for-the-badge&logo=hyprland&logoColor=white" />
  <img src="https://img.shields.io/badge/Quickshell-5e81ac?style=for-the-badge&logo=data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI+PHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0xMiAyQzYuNDggMiAyIDYuNDggMiAxMnM0LjQ4IDEwIDEwIDEwIDEwLTQuNDggMTAtMTBTMTcuNTIgMiAxMiAyeiIvPjwvc3ZnPg==" />
  <img src="https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black" />
</p>

<h1 align="center">Hyprland Configs</h1>

<p align="center">
  Custom <b>Quickshell widgets</b>, <b>hyprlock themes</b>, <b>wallpaper tools</b>, and <b>Caelestia scheme integrations</b> for Hyprland.<br/>
  Built for <code>Caelestia</code> shell on <code>Quickshell 0.3.1+</code>
</p>

---

## <img src="https://cdn-icons-png.flaticon.com/512/3658/3658695.png" width="20"/> What's Inside

<table>
<tr>
<td width="50%">

### `liquidglass` Widgets
> Frosted glass desktop widgets with blur layer effects

| Widget | What it does |
|--------|-------------|
| `clockAnalog` | Analog clock with second ring |
| `clockDigital` | Digital time + date |
| `clockWorld` | Multi-timezone world clock |
| `music` | Now playing info |
| `weather` | Live weather display |
| `calendar` | Calendar view |
| `timer` | Countdown / stopwatch |

</td>
<td width="50%">

### `hyprquickpaper`
> Dock-style wallpaper picker (`Super+W`)

- Horizontal tile picker with zoom
- Keyboard navigation
- Thumbnail caching via ImageMagick

**Requires:** `awww`, `awww-daemon`, `magick`

</td>
</tr>
</table>

---

## <img src="https://cdn-icons-png.flaticon.com/512/2991/2991148.png" width="20"/> hyprlock

Screen locker with multiple layouts + **video background support**.

### Layouts

| Layout | Style |
|--------|-------|
| `layout1` - `layout17` | Static wallpaper backgrounds |
| [`layout_video`](my_configs/hyprlock/layouts/layout_video.conf) | **Video background** via `mpvpaper` |

### Video Background Setup

> Uses [`mpvpaper`](https://github.com/GhostNaN/mpvpaper) to play a video behind a transparent hyprlock screen.

**How it works:**
1. `mpvpaper` renders video fullscreen on a background layer
2. `hyprlock` sits on top with a transparent background
3. On unlock/sleep, `mpvpaper` is killed to free resources

**Files involved:**

| File | Purpose |
|------|---------|
| `layout_video.conf` | hyprlock layout with transparent `background` |
| `hypridle.conf` | Smooth 2min fade to 0% brightness via `scripts/fade-brightness.sh`, restores on activity/resume + suspend |
| `hypr-user.lua` | `Super+L` triggers mpvpaper + hyprlock |
| `wlogout/layout` | Lock button in power menu uses video bg |

**Quick setup:**
```bash
# Place your video
cp ~/my-video.mp4 ~/Wallpapers/Video/background.mp4

# Copy configs
cp my_configs/hyprlock/layouts/layout_video.conf ~/.config/hyprlock/layouts/
cp my_configs/hypr/hypridle.conf ~/.config/hypr/
cp my_configs/caelestia/hypr-user.lua ~/.config/caelestia/
cp my_configs/wlogout/layout ~/.config/wlogout/

# Reload
hyprctl reload
```

> **Tip:** Edit the video path in `hypridle.conf`, `hypr-user.lua`, and `wlogout/layout` to point to your file.

---

## <img src="https://cdn-icons-png.flaticon.com/512/3135/3135783.png" width="20"/> SDDM Theme

> `forest` login screen from [qylock](https://github.com/Darkkal44/qylock)

```bash
sudo mkdir -p /usr/share/sddm/themes
sudo cp -r my_configs/sddm/forest /usr/share/sddm/themes/forest
echo -e "[Theme]\nCurrent=forest" | sudo tee /etc/sddm.conf.d/theme.conf
```

> The `bg.mp4` video (51MB) is not in this repo. Grab it from the [qylock repo](https://github.com/Darkkal44/qylock).

---

## <img src="https://cdn-icons-png.flaticon.com/512/3658695.png" width="20"/> Caelestia Colour Switcher

Cycles through every installed Caelestia colour scheme with a notification after each switch.

**Keybinds** (defined in `variables.lua`):

| Keybind | Variable | Action |
|---------|----------|--------|
| `Super + Alt + ]` | `kbSchemeNext` | Next scheme |
| `Super + Alt + [` | `kbSchemePrev` | Previous scheme |

**Requires:** `caelestia` CLI (`scheme list / set / get`) and schemes installed — see the [caelestia-mods](https://github.com/Loloopsmybad/caelestia-mods) repo for 92 community palettes.

### Add it to your system

```bash
# 1. Copy the script
cp my_configs/hypr/scripts/cycle-scheme.sh ~/.config/hypr/scripts/
chmod +x ~/.config/hypr/scripts/cycle-scheme.sh

# 2. Add to ~/.config/hypr/variables.lua (inside the vars table)
#    kbSchemeNext               = "SUPER + ALT + bracketright",
#    kbSchemePrev               = "SUPER + ALT + bracketleft",

# 3. Add to ~/.config/hypr/hyprland/keybinds.lua
#    create_bind(vars.kbSchemeNext, hl.dsp.exec_cmd("/home/<you>/.config/hypr/scripts/cycle-scheme.sh next"))
#    create_bind(vars.kbSchemePrev, hl.dsp.exec_cmd("/home/<you>/.config/hypr/scripts/cycle-scheme.sh prev"))

# 4. Reload
hyprctl reload
```

---

## <img src="https://cdn-icons-png.flaticon.com/512/3658695.png" width="20"/> Screen Dim

A software screen dim with **both** an automatic and a manual mode:

- **Auto:** after **45s idle** the whole screen dims via a shader overlay and undims the moment you touch the keyboard/mouse (`hypridle` listener). This sits *in front of* your existing 120s hardware-brightness fade to 0% — dim first, then fade, then suspend
- **Manual:** **`Super + Shift + D`** (`kbScreenDim`) toggles the same dim on demand. A manual dim survives idle resumes until you toggle it off again

Mechanics:

- Applies a fragment shader through Hyprland's `decoration:screen_shader` option
- Does **not** touch hardware brightness, so it composes cleanly with the idle `fade-brightness.sh` listeners and works on external monitors too
- Uses `hyprctl eval` (Lua API) because `hyprctl keyword` is currently broken in Hyprland 0.57's Lua config mode
- Shader must be GLSL ES 3.00 (`#version 300 es`) — legacy `varying`/`gl_FragColor` shaders fail to link since Hyprland 0.50

**Files:**

| File | Purpose |
|------|---------|
| `my_configs/hypr/shaders/dim.frag` | The dim shader — edit `DIM` (0.0 = black, 1.0 = no dim) to taste |
| `my_configs/hypr/scripts/dim-screen.sh` | `on` / `off` / `toggle` control script (used by hypridle *and* the keybind) |
| `my_configs/hypr/hypridle.conf` | Auto-dim listener (45s) alongside the brightness fade |

### Add it to your system

```bash
mkdir -p ~/.config/hypr/shaders
cp my_configs/hypr/shaders/dim.frag ~/.config/hypr/shaders/
cp my_configs/hypr/scripts/dim-screen.sh ~/.config/hypr/scripts/
chmod +x ~/.config/hypr/scripts/dim-screen.sh

# hypridle.conf — auto dim:
#    listener {
#        timeout = 45
#        on-timeout = ~/.config/hypr/scripts/dim-screen.sh on
#        on-resume = ~/.config/hypr/scripts/dim-screen.sh off auto
#    }

# keybinds.lua — manual toggle:
#    create_bind(vars.kbScreenDim, hl.dsp.exec_cmd("/home/<you>/.config/hypr/scripts/dim-screen.sh toggle"))

hyprctl reload && pkill hypridle; hypridle &
```

Or just run `bash install.sh` and pick **3**.

---

## <img src="https://cdn-icons-png.flaticon.com/512/1169331.png" width="20"/> Dolphin Theming (KDE apps)

Makes **Dolphin** (and every other KDE/Qt app: Kate, Ark, ...) follow the active Caelestia scheme.

### How it works

1. The `qtengine` Qt platform theme plugin renders the active scheme into a complete KColorScheme file at `~/.config/qtengine/caelestia.colors` on every `caelestia scheme set`
2. `dolphin-colors.sh` exposes it to the standard KDE colour system:
   - symlinks `~/.local/share/color-schemes/Caelestia.colors` → the qtengine file (always current)
   - registers `ColorScheme=Caelestia` in `kdeglobals` via `kwriteconfig6`
   - nudges running KDE apps with `plasma-apply-colorscheme` (best effort)
3. The script is chained into the Caelestia `postHook` (`~/.config/caelestia/hooks/theme-post.sh`), so every scheme switch re-themes KDE apps automatically — no `theme.py` patching, nothing to re-apply after CLI updates

### Add it to your system

```bash
# 1. Install the qtengine plugin and point Qt at it
yay -S qtengine
#    In your Hyprland env:
#    hl.env("QT_QPA_PLATFORMTHEME", "qtengine")

# 2. Generate the colours file once (any scheme switch does this)
caelestia scheme set -n <some scheme>

# 3. Copy the pieces
cp my_configs/hypr/scripts/dolphin-colors.sh ~/.config/hypr/scripts/
chmod +x ~/.config/hypr/scripts/dolphin-colors.sh
mkdir -p ~/.config/caelestia/hooks
cp my_configs/caelestia/hooks/theme-post.sh ~/.config/caelestia/hooks/

# 4. Point the Caelestia postHook at the chain in ~/.config/caelestia/cli.json
#    "postHook": "bash <home>/.config/caelestia/hooks/theme-post.sh"

# 5. Run once + restart Dolphin
bash ~/.config/hypr/scripts/dolphin-colors.sh
```

Or just run `bash install.sh` and pick **4** (steps 3–5 are automated).

> **Note:** KDE apps read `kdeglobals` at startup — running apps are nudged live where supported, otherwise restart the app after switching schemes.

---

## <img src="https://cdn-icons-png.flaticon.com/512/2885/2885417.png" width="20"/> Install

```bash
bash install.sh
```

```
What do you want to install?
  1) liquidglass widgets
  2) hyprquickpaper wallpaper picker
  3) screen dim mod (auto + Super+Shift+D)
  4) dolphin theming (KDE apps follow Caelestia)
  a) All
  Enter = cancel
```

### Manual

**Widgets:**
```bash
cp -r widgets components fonts icons shell.qml ~/.config/quickshell/liquidglass/
```

**hyprquickpaper:**
```bash
cp -r hyprquickpaper ~/.config/quickshell/
```

**hyprlock:**
```bash
cp my_configs/hyprlock/hyprlock.conf ~/.config/hypr/
cp -r my_configs/hyprlock/layouts ~/.config/hyprlock/
cp -r my_configs/hyprlock/scripts ~/.config/hyprlock/
cp my_configs/hyprlock/colors.conf ~/.config/hyprlock/
```

**Auto-start** — add to `~/.config/hypr/hyprland/execs.lua`:
```lua
hl.exec_cmd("sleep 2 && qs -c liquidglass -d")
hl.exec_cmd("sleep 2 && qs -c hyprquickpaper -d")
```

---

## <img src="https://cdn-icons-png.flaticon.com/512/1827/1827421.png" width="20"/> Configuration

<details>
<summary><b>Widgets</b></summary>

Position/size hardcoded in `shell.qml`. Edit `posX`, `posY`, `widgetWidth`, `widgetHeight` per widget.

</details>

<details>
<summary><b>hyprquickpaper</b></summary>

Config: `~/.config/quickshell/hyprquickpaper/config.json`

| Key | Default | Description |
|-----|---------|-------------|
| `wallpaper_path` | `~/Pictures/Wallpapers` | Wallpaper dir |
| `cache_path` | `~/.cache/quickshell/hyprquickpaper/` | Thumbnail cache |
| `number_of_pictures` | `6` | Visible tiles |
| `height` | `500` | Tile height (px) |
| `border_color` | `#a7c080` | Selected border |

</details>

<details>
<summary><b>hyprlock</b></summary>

Switch layout in `~/.config/hypr/hyprlock.conf`:
```conf
# comment current
# source = $hyprlockDir/layouts/layout5.conf
# uncomment desired
source = $hyprlockDir/layouts/layout_video.conf
```

</details>

---

## <img src="https://cdn-icons-png.flaticon.com/512/4474/4474585.png" width="20"/> Requirements

| Dependency | For |
|------------|-----|
| [Quickshell](https://quickshell.outfoxxed.me/) `0.3.1+` | Widgets |
| [Hyprland](https://hyprland.org/) `0.56+` | Compositor |
| [caelestia](https://github.com/caelestia-dots/shell) CLI | Colour switcher, Dolphin theming |
| [qtengine](https://aur.archlinux.org/packages/qtengine) | Dolphin theming |
| [hyprlock](https://github.com/hyprwm/hyprlock) | Screen locking |
| [mpvpaper](https://github.com/GhostNaN/mpvpaper) | Video backgrounds |
| SDDM | Login screen theme |
| `awww` + `awww-daemon` | hyprquickpaper |
| `magick` / ImageMagick | Thumbnail caching |
| `Barlow Medium` | Widget font |

---

## <img src="https://cdn-icons-png.flaticon.com/512/1169/1169331.png" width="20"/> Credits

| Project | Author |
|---------|--------|
| [liquidglass](https://github.com/notashelf/liquidglass-hyprland) | [notashelf](https://github.com/notashelf) |
| [hyprquickpaper](https://github.com/) | Quickshell wallpaper picker concept |
| [hyprlock](https://github.com/hyprwm/hyprlock) | Hyprland screen locker |
| [mpvpaper](https://github.com/GhostNaN/mpvpaper) | Video background renderer |
| [qylock](https://github.com/Darkkal44/qylock) | SDDM forest theme |

---

<p align="center">
  <sub>Made with <code>love</code> for <a href="https://hyprland.org/">Hyprland</a></sub>
</p>
