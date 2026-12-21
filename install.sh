#!/usr/bin/env bash
#
# HyprSetup — apply this Hyprland rice to a fresh system.
#
# The tracked dotfiles are *symlinked* from this repo into $HOME, so editing
# ~/.config/... edits the repo and `git status` shows your changes. Anything
# already in the way is moved to a timestamped backup directory first, so
# nothing is overwritten destructively.
#
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.hyprland-setup-backup-$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
# Default: full install (dotfiles + packages + shell + SDDM).
# Use --dotfiles-only / --no-* to skip parts.
DO_DOTFILES=1
DO_PACKAGES=1
DO_SHELL=1
DO_SDDM=1

# --- output helpers ---------------------------------------------------------
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_RESET=$'\033[0m' C_BOLD=$'\033[1m'
    C_BLUE=$'\033[1;34m' C_GREEN=$'\033[1;32m'
    C_YELLOW=$'\033[1;33m' C_RED=$'\033[1;31m' C_DIM=$'\033[2m'
else
    C_RESET='' C_BOLD='' C_BLUE='' C_GREEN='' C_YELLOW='' C_RED='' C_DIM=''
fi

log()   { printf '%s::%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok()    { printf '%sok%s      %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn()  { printf '%s!!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
err()   { printf '%sxx%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; }
die()   { err "$*"; exit 1; }
step()  { printf '\n%s==>%s %s%s%s\n' "$C_BOLD$C_BLUE" "$C_RESET" "$C_BOLD" "$*" "$C_RESET"; }
runlog(){ printf '%s   + %s%s\n' "$C_DIM" "$*" "$C_RESET"; }

on_error() {
    local code=$?
    err "failed (exit $code) at ${BASH_SOURCE[1]:-${BASH_SOURCE[0]}}:${BASH_LINENO[0]}"
    err "command: ${BASH_COMMAND}"
    exit "$code"
}
trap on_error ERR

usage() {
    cat <<EOF
Usage: ./install.sh [options]

Installs the full HyprSetup setup by default:
  - link configs/scripts/cursor/wallpapers/desktop entries into \$HOME
  - install packages from packages/pacman.txt and packages/aur.txt
  - link shell files and install oh-my-zsh + mauveine theme
  - install the SDDM theme (uses sudo)

Existing files are backed up before being replaced.

Options:
  -n, --dry-run        Show what would happen without changing anything
      --dotfiles-only  Only link dotfiles/configs/scripts (skip packages/shell/SDDM)
      --no-packages    Skip package installation
      --no-shell       Skip .zshrc/.bashrc and oh-my-zsh/theme setup
      --no-sddm        Skip SDDM theme installation
  -h, --help           Show this help

Examples:
  ./install.sh                        # full install (default)
  ./install.sh --dry-run              # preview full install (no changes)
  ./install.sh --dotfiles-only        # only link dotfiles/configs
  ./install.sh --no-packages          # full install, but skip pacman/AUR
  ./install.sh --no-sddm --no-shell   # dotfiles + packages only

Notes:
  - Package install uses pacman/paru and may prompt for sudo/password.
  - SDDM install uses sudo and writes to /usr/share/sddm and /etc/sddm.conf.d.
  - --dry-run prints the commands/actions without making changes.
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=1 ;;
        --dotfiles-only) DO_PACKAGES=0; DO_SHELL=0; DO_SDDM=0 ;;
        --no-packages) DO_PACKAGES=0 ;;
        --no-shell) DO_SHELL=0 ;;
        --no-sddm) DO_SDDM=0 ;;
        -p|--packages) DO_PACKAGES=1 ;;
        -s|--shell) DO_SHELL=1 ;;
        --sddm) DO_SDDM=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Unknown option: $1 (try --help)" ;;
    esac
    shift
done

# --- counters ---------------------------------------------------------------
COUNT_LINKED=0
COUNT_OK=0
COUNT_BACKED_UP=0
COUNT_MISSING=0
COUNT_WARN=0

# Back up $dst inside $BACKUP_DIR, preserving its path relative to $HOME.
backup_path() {
    printf '%s/%s' "$BACKUP_DIR" "${1#"$HOME"/}"
}

# run <cmd...> — print and execute a command (or just print on dry-run).
run() {
    runlog "$*"
    if [ "$DRY_RUN" = 1 ]; then
        return 0
    fi
    "$@"
}

# link <src> <dst> — symlink src at dst, backing up whatever was there.
link() {
    local src=$1 dst=$2
    if [ ! -e "$src" ] && [ ! -L "$src" ]; then
        warn "missing source, skipping: $src"
        COUNT_MISSING=$((COUNT_MISSING + 1))
        return 0
    fi
    if [ "$DRY_RUN" = 1 ]; then
        [ -d "$(dirname "$dst")" ] || log "mkdir   $(dirname "$dst")"
    else
        mkdir -p "$(dirname "$dst")"
    fi

    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        ok "$dst ${C_DIM}(already linked)${C_RESET}"
        COUNT_OK=$((COUNT_OK + 1))
        return 0
    fi

    if [ -e "$dst" ] || [ -L "$dst" ]; then
        local b; b="$(backup_path "$dst")"
        if [ "$DRY_RUN" = 1 ]; then
            log "backup  $dst -> $b"
        else
            mkdir -p "$(dirname "$b")"
            mv "$dst" "$b"
            log "backup  $dst -> $b"
        fi
        COUNT_BACKED_UP=$((COUNT_BACKED_UP + 1))
    fi

    if [ "$DRY_RUN" = 1 ]; then
        log "link    $dst -> $src"
    else
        ln -s "$src" "$dst"
        log "link    $dst -> $src"
    fi
    COUNT_LINKED=$((COUNT_LINKED + 1))
}

# Ensure helper scripts in local/bin are executable in the repo.
ensure_exec() {
    local f
    for f in "$REPO_DIR"/local/bin/*; do
        [ -f "$f" ] || continue
        if [ ! -x "$f" ]; then
            if [ "$DRY_RUN" = 1 ]; then
                log "chmod   +x $f"
            else
                chmod +x "$f"
                log "chmod   +x $f"
            fi
        fi
    done
}

step "HyprSetup"
log "Repo:   $REPO_DIR"
log "Target: $HOME"
log "Backup: $BACKUP_DIR ${C_DIM}(created only if needed)${C_RESET}"
[ "$DRY_RUN" = 1 ] && warn "dry run: no files will be changed, no packages installed"

if [ "$DO_PACKAGES" = 1 ] && [ "$DO_SHELL" = 1 ] && [ "$DO_SDDM" = 1 ]; then
    MODE="full install (dotfiles + packages + shell + sddm)"
elif [ "$DO_PACKAGES" = 0 ] && [ "$DO_SHELL" = 0 ] && [ "$DO_SDDM" = 0 ]; then
    MODE="dotfiles only"
else
    MODE="dotfiles"
    [ "$DO_PACKAGES" = 1 ] && MODE="$MODE + packages"
    [ "$DO_SHELL" = 1 ] && MODE="$MODE + shell"
    [ "$DO_SDDM" = 1 ] && MODE="$MODE + sddm"
fi
log "Mode: $MODE"

# --- sanity checks ----------------------------------------------------------
[ -d "$REPO_DIR/config" ] || die "missing $REPO_DIR/config (are you running from the repo?)"
command -v ln >/dev/null 2>&1 || die "'ln' not found"
command -v readlink >/dev/null 2>&1 || die "'readlink' not found"
[ -f "$REPO_DIR/packages/pacman.txt" ] || warn "missing packages/pacman.txt"
[ -f "$REPO_DIR/packages/aur.txt" ] || warn "missing packages/aur.txt"

# --- dotfiles ---------------------------------------------------------------
if [ "$DO_DOTFILES" = 1 ]; then

# --- ~/.config/<name> -------------------------------------------------------
step "Linking config directories (~/.config)"
for src in "$REPO_DIR"/config/*; do
    link "$src" "$HOME/.config/$(basename "$src")"
done

# --- ~/.local/bin/<script> --------------------------------------------------
step "Linking helper scripts (~/.local/bin)"
if [ "$DRY_RUN" = 1 ]; then
    [ -d "$HOME/.local/bin" ] || log "mkdir   $HOME/.local/bin"
else
    mkdir -p "$HOME/.local/bin"
fi
ensure_exec
for src in "$REPO_DIR"/local/bin/*; do
    name="$(basename "$src")"
    case "$name" in
        __pycache__|*.pyc|*.pyo) log "skip    $name (not a helper script)"; continue ;;
    esac
    link "$src" "$HOME/.local/bin/$name"
done

# --- ~/.local/share/applications/<desktop file> ------------------------------
step "Linking desktop entries (~/.local/share/applications)"
if [ "$DRY_RUN" = 1 ]; then
    [ -d "$HOME/.local/share/applications" ] || log "mkdir   $HOME/.local/share/applications"
else
    mkdir -p "$HOME/.local/share/applications"
fi
for src in "$REPO_DIR"/local/applications/*; do
    link "$src" "$HOME/.local/share/applications/$(basename "$src")"
done

# --- dark theme defaults (GSettings / libadwaita) -----------------------------
# GTK3/GTK4 settings.ini files above are already dark; these keys are what
# GTK4/libadwaita apps and portals read through dconf.
step "Applying dark theme defaults (gsettings)"
if command -v gsettings >/dev/null 2>&1; then
    apply_gsetting() {
        local schema=$1 key=$2 value=$3
        if [ "$DRY_RUN" = 1 ]; then
            runlog "gsettings set $schema $key \"$value\""
            return 0
        fi
        if gsettings set "$schema" "$key" "$value" 2>/dev/null; then
            ok "gsettings $schema $key = $value"
        else
            warn "gsettings failed: $schema $key (schema/key missing or no dconf session?)"
            COUNT_WARN=$((COUNT_WARN + 1))
        fi
    }
    apply_gsetting org.gnome.desktop.interface color-scheme 'prefer-dark'
    apply_gsetting org.gnome.desktop.interface gtk-theme 'catppuccin-mocha-mauve-standard+default'
    # libadwaita accents are a fixed set; 'purple' is the closest to Mocha
    # mauve (#cba6f7). Without this, GTK4 selection highlights stay blue.
    apply_gsetting org.gnome.desktop.interface accent-color 'purple'

    # blueman-applet runs only as the BlueZ pairing agent; the Waybar
    # custom/bluetooth module is the UI, so hide Blueman's tray icons.
    if command -v blueman-applet >/dev/null 2>&1; then
        apply_gsetting org.blueman.general plugin-list "['!StatusNotifierItem', '!StatusIcon']"
    else
        log "blueman-applet not found; skipping blueman gsettings"
    fi
else
    warn "gsettings not found; skipping GTK/libadwaita dark-theme defaults"
    COUNT_WARN=$((COUNT_WARN + 1))
fi

# --- cursor theme -----------------------------------------------------------
step "Linking cursor theme"
link "$REPO_DIR/share/icons/mavuika-cursor" \
     "$HOME/.local/share/icons/mavuika-cursor"

# --- wallpapers (link each entry so your own wallpapers survive) ------------
step "Linking wallpapers (~Pictures/Wallpapers)"
if [ "$DRY_RUN" = 1 ]; then
    [ -d "$HOME/Pictures/Wallpapers" ] || log "mkdir   $HOME/Pictures/Wallpapers"
else
    mkdir -p "$HOME/Pictures/Wallpapers"
fi
wall_count=0
for src in "$REPO_DIR"/pictures/Wallpapers/*; do
    [ -e "$src" ] || continue
    link "$src" "$HOME/Pictures/Wallpapers/$(basename "$src")"
    wall_count=$((wall_count + 1))
done
[ "$wall_count" -gt 0 ] || warn "no wallpapers found in $REPO_DIR/pictures/Wallpapers"

else
    log "Skipping dotfiles linking"
fi

# --- shell files (opt-in) ---------------------------------------------------
if [ "$DO_SHELL" = 1 ]; then
    step "Linking shell files (--shell)"
    link "$REPO_DIR/shell/zshrc"  "$HOME/.zshrc"
    link "$REPO_DIR/shell/bashrc" "$HOME/.bashrc"
    # The mauveine theme (and oh-my-zsh clone) lives in the standalone
    # theme installer; --install-oh-my-zsh preserves --shell's old
    # auto-clone behaviour.
    theme_args=(--install-oh-my-zsh)
    [ "$DRY_RUN" = 1 ] && theme_args+=(--dry-run)
    log "Running shell/install-theme.sh ${theme_args[*]}"
    bash "$REPO_DIR/shell/install-theme.sh" "${theme_args[@]}"
else
    log "Skipping shell files (--no-shell)"
fi

# --- packages (opt-in) ------------------------------------------------------
read_list() { sed -E 's/[[:space:]]*#.*$//' "$1" | grep -vE '^[[:space:]]*$' || true; }

if [ "$DO_PACKAGES" = 1 ]; then
    step "Installing packages (--packages)"
    command -v pacman >/dev/null 2>&1 || die "pacman not found (this setup targets Arch Linux)"

    mapfile -t pkgs < <(read_list "$REPO_DIR/packages/pacman.txt")
    log "Found ${#pkgs[@]} pacman packages in packages/pacman.txt"

    # pipewire-jack and jack2 both provide "jack" and cannot coexist. Prefer
    # PipeWire's bridge (this setup uses PipeWire for all audio).
    if pacman -Q jack2 >/dev/null 2>&1 && printf '%s\n' "${pkgs[@]}" | grep -qx pipewire-jack; then
        warn "jack2 is installed and conflicts with pipewire-jack; removing jack2"
        if [ "$DRY_RUN" = 1 ]; then
            runlog "sudo pacman -Rdd --noconfirm jack2"
        else
            sudo pacman -Rdd --noconfirm jack2
        fi
    fi

    if [ "${#pkgs[@]}" -gt 0 ]; then
        log "Installing official packages with pacman (this may take a while)..."
        if [ "$DRY_RUN" = 1 ]; then
            runlog "sudo pacman -S --needed --noconfirm ${pkgs[*]}"
        else
            run sudo pacman -S --needed --noconfirm "${pkgs[@]}"
            ok "pacman packages installed/verified"
        fi
    else
        warn "No pacman packages found in packages/pacman.txt"
    fi

    mapfile -t aur < <(read_list "$REPO_DIR/packages/aur.txt")
    log "Found ${#aur[@]} AUR packages in packages/aur.txt"
    if [ "${#aur[@]}" -gt 0 ]; then
        if command -v paru >/dev/null 2>&1; then
            log "Installing AUR packages with paru (this may take a while)..."
            if [ "$DRY_RUN" = 1 ]; then
                runlog "paru -S --needed --noconfirm ${aur[*]}"
            else
                run paru -S --needed --noconfirm "${aur[@]}"
                ok "AUR packages installed/verified"
            fi
        else
            warn "paru not found; skipping AUR packages."
            warn "Bootstrap paru first (see README), then re-run: ./install.sh --packages"
            COUNT_WARN=$((COUNT_WARN + 1))
        fi
    fi
else
    log "Skipping packages (--no-packages)"
fi

# --- SDDM theme (opt-in, needs root) ----------------------------------------
if [ "$DO_SDDM" = 1 ]; then
    step "Installing SDDM theme (--sddm)"
    log "This step needs sudo/root to write to /usr/share/sddm and /etc/sddm.conf.d"
    if [ "$DRY_RUN" = 1 ]; then
        runlog "sudo bash $REPO_DIR/sddm/install.sh"
    else
        run sudo bash "$REPO_DIR/sddm/install.sh"
    fi
else
    log "Skipping SDDM theme (--no-sddm)"
fi

# --- summary ----------------------------------------------------------------
step "Summary"
printf '  linked:     %s\n' "$COUNT_LINKED"
printf '  already ok: %s\n' "$COUNT_OK"
printf '  backed up:  %s\n' "$COUNT_BACKED_UP"
printf '  missing:    %s\n' "$COUNT_MISSING"
printf '  warnings:   %s\n' "$COUNT_WARN"
if [ -d "$BACKUP_DIR" ]; then
    printf '  backups:    %s\n' "$BACKUP_DIR"
else
    printf '  backups:    (none needed)\n'
fi

printf '\n%sNext steps%s\n' "$C_BOLD" "$C_RESET"
printf '  * Log out and back in (or reboot) to start the new session.\n'
printf '  * Reload Hyprland after config edits:  hyprctl reload\n'
if [ "$DO_PACKAGES" = 0 ] || [ "$DO_SHELL" = 0 ] || [ "$DO_SDDM" = 0 ]; then
    printf '  * Full install:       ./install.sh\n'
fi
if [ "$DO_PACKAGES" = 0 ]; then
    printf '  * Packages only:      ./install.sh --dotfiles-only --packages  (or re-run without --no-packages)\n'
fi
if [ "$DO_SHELL" = 0 ]; then
    printf '  * Shell only:         ./install.sh --dotfiles-only --shell     (or re-run without --no-shell)\n'
fi
if [ "$DO_SDDM" = 0 ]; then
    printf '  * SDDM only:          ./install.sh --dotfiles-only --sddm      (or re-run without --no-sddm)\n'
fi
printf '\nKeybindings cheat sheet: docs/hyprland-keybindings.md\n'

