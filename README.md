# HyprSetup

My personal Hyprland rice (Arch Linux), packaged so it can be re-applied on a
fresh install or a different machine. Theme is **Catppuccin Mocha** throughout.

The installer **symlinks** the tracked files into `$HOME`, so editing
`~/.config/...` edits the repo and `git status` shows your changes. Anything
already in the way is moved to a timestamped backup first.

## Contents

| Path | What it is |
|---|---|
| `config/hypr/` | Hyprland (`hyprland.lua`), `hyprlock`, `hypridle`, `hyprpaper`, `hyprsunset` |
| `config/waybar/` | Waybar bar (`config.jsonc`, `style.css`) and the music popup (`music-panel.css`) |
| `config/wofi/` | App launcher / dmenu (`config`) and wallpaper picker (`wallpaper`) |
| `config/dunst/` | Notification daemon |
| `config/kitty/` | Terminal |
| `config/gtk-3.0`, `config/gtk-4.0` | GTK theme / cursor settings |
| `config/qt6ct/` | Qt6 theming + Catppuccin colour scheme |
| `config/mimeapps.list` | Default applications |
| `local/bin/` | Helper scripts: `power-menu`, `network-menu`, `network-status`, `bluetooth-menu`, `bluetooth-status`, `bluetooth-toggle`, `music-status`, `music-panel`, `clipboard-menu`, `screenshot`, `wallpaper-picker`, `hdmi-brightness`, `hdmi-soft-light`, `hdmi-soft-light-indicator`, `build-hdmi-ctm`, `fastfetch-rice` + `fastfetch-rice.py` helper (centered, width-responsive fastfetch wrapper wired to `fastfetch` in `.zshrc`) |
| `share/icons/mavuika-cursor/` | Cursor theme |
| `pictures/Wallpapers/` | Wallpapers used by `hyprpaper` and `hyprlock` |
| `sddm/` | Custom Catppuccin SDDM login theme + installer |
| `shell/` | `.zshrc` / `.bashrc`, the `mauveine` zsh theme and its standalone `install-theme.sh` (rc files + theme linked only with `--shell`) |
| `packages/` | Package lists for a fresh install |
| `docs/hyprland-keybindings.md` | Full keybinding cheat sheet |

Dark mode is the system default: the GTK3/GTK4 settings files request
Catppuccin Mocha with `gtk-application-prefer-dark-theme=1`, Qt6ct enables its
tracked Catppuccin palette, and `install.sh` sets the GSettings keys
`color-scheme=prefer-dark` and `gtk-theme=catppuccin-mocha-mauve-standard+default`
used by GTK4/libadwaita apps.

## Requirements

Arch Linux (or an Arch-based distro). A working `pacman` and, for the AUR
packages, `paru`. Internet access for packages and fonts.

## Quick start

```sh
git clone <this-repo-url> ~/HyprSetup
cd ~/HyprSetup
./install.sh --dry-run     # preview the full install (no changes)
./install.sh               # full install (dotfiles + packages + shell + SDDM)
```

`./install.sh` is the main installer. By default it does everything:

- links configs/scripts/cursor/wallpapers/desktop entries into `$HOME`
- installs packages from `packages/pacman.txt` and `packages/aur.txt`
- links shell files and installs oh-my-zsh + the `mauveine` theme
- installs the SDDM theme (asks for sudo)

The installer prints each step, shows the exact command being run, and ends
with a summary (linked/backed up/warnings). On errors it stops and reports the
failing command/line instead of exiting silently.

If you want only part of the setup:

```sh
./install.sh --dotfiles-only              # only link dotfiles/configs
./install.sh --no-packages                # skip pacman/AUR package install
./install.sh --no-shell                   # skip .zshrc/.bashrc/oh-my-zsh/theme
./install.sh --no-sddm                    # skip SDDM theme install
./install.sh --no-packages --no-sddm      # dotfiles + shell only
```

Log out and back in (or reboot) to start the new session.

## Installer options

| Option | Effect |
|---|---|
| *(none)* | Full install: dotfiles + packages + shell + SDDM |
| `-n`, `--dry-run` | Show what would happen, change nothing |
| `--dotfiles-only` | Only link dotfiles/configs/scripts (skip packages/shell/SDDM) |
| `--no-packages` | Skip pacman/AUR package install |
| `--no-shell` | Skip shell files / oh-my-zsh / mauveine theme |
| `--no-sddm` | Skip SDDM theme install |
| `-h`, `--help` | Usage |

## What gets linked where

```
repo/config/<name>            ->  ~/.config/<name>
repo/local/bin/<script>       ->  ~/.local/bin/<script>
repo/share/icons/mavuika-cursor -> ~/.local/share/icons/mavuika-cursor
repo/pictures/Wallpapers/<x>  ->  ~/Pictures/Wallpapers/<x>
repo/shell/zshrc              ->  ~/.zshrc      (with --shell)
repo/shell/bashrc             ->  ~/.bashrc     (with --shell)
repo/shell/themes/mauveine.zsh-theme -> ~/.oh-my-zsh/custom/themes/mauveine.zsh-theme (with --shell)
```

Existing files are moved to `~/.hyprland-setup-backup-<timestamp>/` before being
replaced. To restore one, move it back from there.

## Portability

All machine-specific paths are expressed portably, so the same repo works under
a different username:

- `hyprland.lua` uses `os.getenv("HOME")` (it is a Lua config).
- `hyprlock.conf` / `hyprpaper.conf` use `$HOME` (hyprlang expands it).
- `waybar/config.jsonc` uses `$HOME` (Waybar runs commands through `/bin/sh`).
- `qt6ct.conf` uses `~/` (qt6ct resolves it against your home directory).
- `wofi` uses its default cache location (no hard-coded path).

## Installing paru (AUR helper)

`paru` is itself an AUR package, so bootstrap it once before using
`--packages`:

```sh
sudo pacman -S --needed base-devel git cargo # cargo is needed to build paru
git clone https://aur.archlinux.org/paru.git /tmp/paru
cd /tmp/paru && makepkg -si
```

Then `./install.sh` can install the rest of the AUR packages (package install
runs by default). The installer runs pacman/paru in the foreground (no hidden
output), so you can see progress and any prompts/errors.

## SDDM login theme

`sddm/` contains a custom Catppuccin Mocha greeter. Install it with:

```sh
./install.sh --sddm
```

or directly:

```sh
sudo bash ~/HyprSetup/sddm/install.sh
```

It installs the theme to `/usr/share/sddm/themes/catppuccin-mocha-custom` and
config to `/etc/sddm.conf.d/50-custom.conf`, without restarting SDDM. Rollback
instructions are printed at the end.

## zsh theme only (mauveine)

`shell/install-theme.sh` installs just the `mauveine` oh-my-zsh theme —
no rc files, no Hyprland configs:

```sh
./shell/install-theme.sh                 # symlink into ~/.oh-my-zsh/custom/themes/
./shell/install-theme.sh --dry-run       # show what would happen
./shell/install-theme.sh --copy          # copy instead of symlinking
./shell/install-theme.sh --install-oh-my-zsh   # clone oh-my-zsh first if missing
./shell/install-theme.sh --uninstall     # remove the installed link/copy
```

It works from a copy of `shell/` alone, backs up any existing destination
file to `~/.mauveine-backup-<timestamp>/`, and never edits `~/.zshrc` —
make sure it sets `ZSH_THEME="mauveine"`. `./install.sh --shell` installs
the rc files as before and delegates the theme (and oh-my-zsh clone) to
this script.

## Cursor theme

`mavuika-cursor` ships in this repo. `install.sh` links it into
`~/.local/share/icons/`. The cursor is selected in `hyprland.lua` and in the
GTK settings.

## NVIDIA / HDMI

The laptop panel (`eDP-1`) is driven by Intel `i915`; the HDMI port is wired to
the GTX 1050 Ti (Pascal). The open-source `nouveau` driver causes repeated
`ttm_validate` failures under Hyprland, which shows up as flicker/tearing on the
external monitor. This machine therefore uses the proprietary **580xx** branch
(the last branch supporting Pascal): `nvidia-580xx-dkms` + `nvidia-580xx-utils`.

Boot setup required for Wayland:
- `nvidia-drm.modeset=1 nvidia_drm.fbdev=1 module_blacklist=nouveau` in `/etc/kernel/cmdline`
- `MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)` in `/etc/mkinitcpio.conf`, then `mkinitcpio -P`
- blacklist `nouveau` and set `options nvidia-drm modeset=1 fbdev=1` in `/etc/modprobe.d/`
- `GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME` and `LIBVA_DRIVER_NAME` in `hyprland.lua`

A backup of the original files and a `rollback.sh` live in
`~/.local/share/hyprland-setup/nvidia-backup/`.

### Discord / NVIDIA PRIME workaround

Driver `580.196.07` reliably hits a `nv_dma_release_sgt()` use-after-free when
a client imports dma-bufs into `nvidia_drm`. Discord's Voice process triggered
it and hung the compositor while PipeWire audio kept playing. Since Hyprland
must stay on `nvidia-drm` for `HDMI-A-1`, Discord is launched by
`local/bin/discord-software` instead of the stock desktop entry:

- `DRI_PRIME=0`, Intel VA-API, no NVIDIA GBM/GLX for the app
- forces Discord's `enableHardwareAcceleration=false` setting (the launcher
  strips arbitrary Chromium flags)
- desktop override lives in `local/applications/discord.desktop` and is linked
  into `~/.local/share/applications/` by `install.sh`

## HDMI brightness / eye strain

The monitor's hardware backlight is controlled over DDC/CI and never touches
`eDP-1`:

```sh
~/.local/bin/hdmi-brightness down   # brightness keys do this
~/.local/bin/hdmi-brightness reset  # SUPER+B
```

When DDC brightness is already at its minimum, `hdmi-soft-light` applies an
additional **per-output color transform** to `HDMI-A-1` only. It does not change
the laptop panel and it does not use hyprsunset (which used to dim both screens).
The daemon keeps the transform alive; if it exits, Hyprland restores normal
colors.

```sh
~/.local/bin/build-hdmi-ctm             # build/install the CTM daemon
~/.local/bin/hdmi-soft-light start      # autostarted at 0.70
~/.local/bin/hdmi-soft-light set 0.55   # stronger dim
~/.local/bin/hdmi-soft-light set 0.70 0.72 0.85  # slightly warmer
~/.local/bin/hdmi-soft-light off        # restore normal colors
~/.local/bin/hdmi-soft-light status
```

The Waybar module next to the volume/backlight controls shows a sun at 100% or
a moon with the current percentage when dimmed. It is hidden while `HDMI-A-1`
is disconnected and reappears automatically when HDMI is detected. Click it to
toggle; scroll on it to adjust by 0.05. To restart Waybar after editing its
config:

```sh
pkill waybar
hyprctl dispatch "hl.dsp.exec_cmd('waybar')"
```

## Bluetooth

Bluetooth uses BlueZ (`bluez` + `bluez-utils`) plus Blueman (`blueman`) and
three Waybar helpers:

- **Left-click the icon** opens `bluetooth-menu`: turn the radio on/off,
  connect or disconnect a known device, pair a device that is not paired yet,
  scan for new devices, or open Blueman's Bluetooth Manager.
- **Right-click the icon** runs `bluetooth-toggle` to turn the radio on/off.
- `bluetooth-status` supplies the icon, tooltip and CSS class. The tooltip
  lists each connected device with its battery percentage when the device
  reports one. It polls every 5s and refreshes immediately after a menu action.

`blueman-applet` starts at login only to provide BlueZ's pairing agent, so
passkey/PIN prompts appear in a GUI dialog instead of a terminal. Its tray icon
is disabled in `install.sh` (`org.blueman.general plugin-list`), keeping
`custom/bluetooth` as the single Bluetooth indicator. A failed connection shows
the actual BlueZ error in a notification (for example "device did not respond"
or "connection already in progress") instead of opening a terminal. The menu
opens `blueman-manager` only when pairing needs a passkey dialog; it is also
available from the menu's "Open Bluetooth Manager" row.

If Bluetooth was soft-blocked by rfkill (laptop Fn key or a stale saved state),
the icon turns yellow and the tooltip says so; right-clicking the icon unblocks
it and turns the radio on. Hard blocks from a hardware switch need that switch
turned back on.

Keep a new device in pairing mode while scanning. Devices BlueZ already knows
show up in the main menu; an unpaired one goes through the proper pair flow
instead of a bare `connect`, so you are not left with a `Trusted: yes` /
`Paired: no` half-pair.

The menu can be inspected without opening wofi:

```sh
~/.local/bin/bluetooth-menu --print
~/.local/bin/bluetooth-menu --parse-scan < scan.log   # debug a saved scan log
```

## Music player

The Waybar module to the left of the Bluetooth icon shows
`Song title - Artist` for any MPRIS player and hides itself when nothing is
playing or paused. Left-click opens a small GTK layer-shell popup below the
module; scroll up/down on the module skips to the previous/next track. The
popup shows cover art, a seek bar, play/pause, previous/next, repeat
(none → track → playlist), shuffle, and synced lyrics from LRCLIB with the
current line highlighted.

```sh
~/.local/bin/music-panel toggle          # open under the module/cursor
~/.local/bin/music-panel toggle-right    # SUPER+M, right-aligned
~/.local/bin/music-panel previous
~/.local/bin/music-panel next
~/.local/bin/music-panel play-pause
~/.local/bin/music-panel loop
~/.local/bin/music-panel shuffle
```

The status helper always passes an explicit player to `playerctl`, because the
default player can be a stale browser MPRIS instance. Cover art and lyrics are
cached under `~/.cache/waybar-music/`. Escape closes the popup; Space toggles
playback while it has keyboard focus.

## Video playback

VLC is the only video player. The `vlc-plugin-ffmpeg` package (with the `ass`,
`freetype`, `srt`, `dca` and `mpeg2` plugins) provides the codecs needed for
common Windows formats: WMV/ASF, AVI with DivX/XviD, MP4/MKV with H.264 or
HEVC, MPEG-2 video, DTS audio and subtitles. Video file types already default
to `vlc.desktop`.

## Keybindings

`mainMod` is **SUPER** (Windows key), with an i3-style layout. See
[`docs/hyprland-keybindings.md`](docs/hyprland-keybindings.md) for the full
table. Highlights:

| Keys | Action |
|---|---|
| `SUPER + Return` | Terminal (kitty) |
| `SUPER + D` | App launcher (wofi) |
| `SUPER + SHIFT + Q` | Close window |
| `SUPER + J/K/L/;` | Focus left/down/up/right |
| `SUPER + SHIFT + J/K/L/;` | Move window |
| `SUPER + 1..0` | Switch workspace |
| `SUPER + R` | Resize mode |
| `SUPER + Escape` | Lock |
| `Print` / `SUPER + Print` / `SUPER + SHIFT + Print` | Screenshot region / full / window (grim/slurp via `~/.local/bin/screenshot`; Flameshot is not bound) |
| `SUPER + SHIFT + V` | Clipboard history |
| `SUPER + W` | Wallpaper picker (wofi + hyprpaper) |
| `SUPER + M` | Music popup (`music-panel toggle-right`) |
| `SUPER + B` | Reset HDMI monitor brightness to 100% |
| `SUPER + SHIFT + B` | Toggle HDMI-only software dimming |
| `SUPER + ALT + brightness down/up` | Lower/raise HDMI software dimming |
| `SUPER + CTRL + -` / `=` | Lower/raise HDMI software dimming (alternative) |

`~/.local/bin/screenshot` can also take `full`, `region`, or `window` as an
argument and copies the result to the clipboard.

## Editing and keeping the repo in sync

Because files are symlinked, just edit them normally:

```sh
vim ~/.config/hypr/hyprland.lua      # edits the repo file
cd ~/HyprSetup && git add -A && git commit -m "tweak gaps"
hyprctl reload
```

## Publishing to GitHub

This repo is already committed locally on branch `main`. To publish it:

```sh
# once, if GitHub CLI is missing
sudo pacman -S github-cli
gh auth login

# create the remote and push
cd ~/HyprSetup
gh repo create HyprSetup --public --source=. --remote=origin --push
```

The commit author was set to a placeholder. If that is not you, fix it before
pushing:

```sh
git config user.name  "Your Name"
git config user.email "you@example.com"
git commit --amend --reset-author --no-edit
```

## Notes

- `packages/system-pacman.txt` and `packages/system-aur.txt` are full snapshots
  of the machine this was captured from, kept for reference. The curated
  `pacman.txt` / `aur.txt` are what `--packages` actually installs.
- Audio goes through PipeWire. `pipewire-jack` conflicts with `jack2`, so
  `--packages` removes `jack2` when present before installing the PipeWire
  JACK bridge.
- GPU drivers (NVIDIA/Intel/AMD) are intentionally left out of the curated
  `pacman.txt` since they are hardware-specific. This machine's Pascal GTX
  1050 Ti uses the 580xx branch, enabled in `aur.txt`; see the NVIDIA / HDMI
  section above for the required boot configuration.
