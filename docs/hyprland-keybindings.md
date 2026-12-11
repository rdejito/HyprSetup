# Hyprland Keybindings (i3-style)

Configured in `~/.config/hypr/hyprland.lua`, which in this repo is symlinked
from `config/hypr/hyprland.lua`, on **Hyprland 0.57**. `SUPER` (the Windows
key) is the main modifier. The source of truth is `hyprland.lua`; this page
summarizes it. There is no `user.lua`.

## Windows

| Keys | Action |
|---|---|
| `SUPER + Return` | Open the terminal (kitty) |
| `SUPER + D` | Open the launcher (`wofi --show drun`) |
| `SUPER + SHIFT + Q` | Close the focused window |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + SHIFT + Space` | Toggle floating |

## Focus

| Keys | Action |
|---|---|
| `SUPER + J` | Focus left |
| `SUPER + K` | Focus down |
| `SUPER + L` | Focus up |
| `SUPER + ;` | Focus right |
| `SUPER + Left / Down / Up / Right` | Same as `J/K/L/;` |

Note: this is i3's home-row layout, **not** vim-style `H/J/K/L`.

## Move windows

| Keys | Action |
|---|---|
| `SUPER + SHIFT + J` | Move window left |
| `SUPER + SHIFT + K` | Move window down |
| `SUPER + SHIFT + L` | Move window up |
| `SUPER + SHIFT + ;` | Move window right |
| `SUPER + SHIFT + Left / Down / Up / Right` | Same as `SHIFT + J/K/L/;` |

## Layout

| Keys | Action |
|---|---|
| `SUPER + H` | dwindle preselect right |
| `SUPER + V` | dwindle preselect down |
| `SUPER + E` | Toggle split orientation (`togglesplit`) |
| `SUPER + W` | Wallpaper picker |

Hyprland's dwindle layout has no real i3 stacking or tabbed mode. The i3
bindings `SUPER+S`, `SUPER+W` (tabbed), `SUPER+A`, `SUPER+Space`,
`SUPER+SHIFT+R`, and scratchpad bindings are intentionally **not** bound.
`SUPER+W` is used for the wallpaper picker instead. `SUPER+SHIFT+C` reloads
the config; Hyprland cannot restart in place without ending the session.

## Workspaces

| Keys | Action |
|---|---|
| `SUPER + 1...9, 0` | Switch to workspace 1-10 |
| `SUPER + SHIFT + 1...9, 0` | Move the focused window to workspace 1-10 |

Workspaces 1-5 are assigned to `eDP-1`; 6-10 are assigned to `HDMI-A-1` and
fall back to the laptop when external monitor is disconnected. Three-finger
horizontal touchpad swipe switches workspace. `SUPER+mouse wheel` is not bound.

## Resize mode

Press `SUPER + R` to enter resize mode. Press `SUPER + R` again, `Return`, or
`Escape` to leave.

| Keys | Action |
|---|---|
| `J` / `Left` | Shrink width |
| `;` / `Right` | Grow width |
| `K` / `Up` | Grow height |
| `L` / `Down` | Shrink height |

## Screenshots, clipboard, wallpaper

| Keys | Action |
|---|---|
| `Print` | `~/.local/bin/screenshot region` |
| `SUPER + Print` | `~/.local/bin/screenshot full` |
| `SUPER + SHIFT + Print` | `~/.local/bin/screenshot window` |
| `SUPER + SHIFT + V` | Clipboard history (`clipboard-menu`) |
| `SUPER + W` | Wallpaper picker (`wallpaper-picker`) |

Screenshots use grim/slurp and copy to clipboard; Flameshot is installed but
not bound.

## System

| Keys | Action |
|---|---|
| `SUPER + SHIFT + C` | Reload the Hyprland config |
| `SUPER + SHIFT + E` | Open `~/.local/bin/power-menu` |
| `SUPER + Escape` | Lock the screen with hyprlock |

## Media, volume, brightness

| Keys | Action |
|---|---|
| `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` | `wpctl` volume +/-5%; locked + repeating |
| `XF86AudioMute` / `XF86AudioMicMute` | Toggle sink/source mute |
| `XF86AudioNext` / `XF86AudioPause` / `XF86AudioPlay` / `XF86AudioPrev` | `playerctl`; locked |
| `SUPER + M` | Toggle the music popup (`music-panel toggle-right`) |
| `XF86MonBrightnessUp` / `XF86MonBrightnessDown` | **HDMI-A-1** brightness via `hdmi-brightness up/down`; locked + repeating |
| `SUPER + B` | Reset HDMI brightness to 100% |
| `SUPER + SHIFT + B` | Toggle HDMI-only software dimming (`hdmi-soft-light toggle`) |
| `SUPER + ALT + XF86MonBrightnessDown` / `...Up` | `hdmi-soft-light dimmer/brighter` |
| `SUPER + CTRL + -` / `SUPER + CTRL + =` | `hdmi-soft-light dimmer/brighter` (alternative) |
| `SUPER + XF86MonBrightnessUp` / `SUPER + XF86MonBrightnessDown` | Laptop `eDP-1` backlight via `brightnessctl`; locked + repeating |

## Mouse

| Keys | Action |
|---|---|
| `SUPER + LMB drag` | Move window |
| `SUPER + RMB drag` | Resize window |
