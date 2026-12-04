# Hyprland Keybindings (i3-style)

Configured in `~/.config/hypr/user.lua` (Hyprland 0.57). `SUPER` (the Windows
key) is the main modifier.

## Windows

| Keys | Action |
|---|---|
| `SUPER + Return` | Open the terminal |
| `SUPER + D` | Open the launcher |
| `SUPER + SHIFT + Q` | Close the focused window |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + SHIFT + Space` | Toggle floating |
| `SUPER + C` | Close the focused window (shell's old close key) |

## Focus

| Keys | Action |
|---|---|
| `SUPER + H` | Focus left |
| `SUPER + J` | Focus down |
| `SUPER + K` | Focus up |
| `SUPER + L` | Focus right |
| `SUPER + Left / Down / Up / Right` | Same as above |
| `SUPER + Space` | Focus the next tiled/floating window (i3 focus-mode toggle) |
| `SUPER + A` | Focus the previous window (no parent-container focus in dwindle) |

## Move windows

| Keys | Action |
|---|---|
| `SUPER + SHIFT + H` | Move window left |
| `SUPER + SHIFT + J` | Move window down |
| `SUPER + SHIFT + K` | Move window up |
| `SUPER + SHIFT + L` | Move window right |
| `SUPER + SHIFT + Left / Down / Up / Right` | Same as above |

## Layout

| Keys | Action |
|---|---|
| `SUPER + S` | Toggle the split (closest to i3 stacking) |
| `SUPER + W` | Toggle a tabbed window group (closest to i3 tabbed) |
| `SUPER + E` | Toggle split orientation |
| `SUPER + minus` | Show/hide the scratchpad workspace |
| `SUPER + SHIFT + minus` | Move the focused window to the scratchpad |

Hyprland's dwindle layout has no real stacking or tabbed mode, so `S` and `W`
use the closest available features.

## Workspaces

| Keys | Action |
|---|---|
| `SUPER + 1...9, 0` | Switch to workspace 1-10 |
| `SUPER + SHIFT + 1...9, 0` | Move the focused window to workspace 1-10 |
| `SUPER + mouse wheel` | Previous/next existing workspace |

## Resize mode

Press `SUPER + R` to enter resize mode. Press it again, or `Return`, `Escape`
or `r`, to leave.

| Keys | Action |
|---|---|
| `H` / `Left` | Shrink width |
| `L` / `Right` | Grow width |
| `K` / `Up` | Shrink height |
| `J` / `Down` | Grow height |

## System

| Keys | Action |
|---|---|
| `SUPER + SHIFT + C` | Reload the Hyprland config |
| `SUPER + SHIFT + R` | Reload the Hyprland config (no in-place restart) |
| `SUPER + SHIFT + E` | Open the shell's power/exit menu |

## Shell actions moved off i3's keys

| Keys | Action |
|---|---|
| `SUPER + I` | Infinite Desktop on/off |
| `SUPER + CTRL + A` | Quick controls |
| `SUPER + CTRL + W` | Wallpaper picker |
| `SUPER + CTRL + E` | File manager |
| `SUPER + ALT + R` | Screen recording |
| `SUPER + ALT + L` | Lock the screen |
| `SUPER + ALT + H` | Minimize the focused window |
| `SUPER + ALT + SHIFT + H` | Restore the last minimized window |
| `ALT + Space` | Second launcher key |

## Mouse

| Keys | Action |
|---|---|
| `SUPER + LMB drag` | Move window |
| `SUPER + RMB drag` | Resize window |

## i3 bindings without a real Hyprland equivalent

| Keys | i3 action | What this config does |
|---|---|---|
| `SUPER + S` | Stacking layout | Toggles the split |
| `SUPER + W` | Tabbed layout | Toggles a window group |
| `SUPER + A` | Focus parent | Focuses the previous window |
| `SUPER + Space` | Focus tiling/floating | Cycles tiled/floating windows |
| `SUPER + SHIFT + R` | Restart i3 in place | Reloads the config (no in-place restart in Hyprland) |
