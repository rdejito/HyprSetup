#!/usr/bin/env bash
#
# install-theme.sh — install only the `mauveine` oh-my-zsh theme.
#
# Standalone companion to ../install.sh: it links (or copies) just
# themes/mauveine.zsh-theme into your oh-my-zsh custom themes directory,
# without touching ~/.zshrc or ~/.bashrc. Paths are resolved relative to
# this script, so a copy of this `shell/` directory on its own is enough
# to install the theme on another machine.
#
# Anything already in the way is moved to a timestamped backup first
# (~/.mauveine-backup-<timestamp>/), so nothing is overwritten destructively.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/themes/mauveine.zsh-theme"
# Deliberately not $ZSH: that variable leaks in from interactive shells and
# need not point at the install target. Override with OMZ_DIR/ZSH_CUSTOM.
OMZ_DIR="${OMZ_DIR:-$HOME/.oh-my-zsh}"
CUSTOM_DIR="${ZSH_CUSTOM:-$OMZ_DIR/custom}"
DST="$CUSTOM_DIR/themes/mauveine.zsh-theme"
BACKUP_DIR="$HOME/.mauveine-backup-$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
COPY=0
INSTALL_OMZ=0
UNINSTALL=0

log()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<EOF
Usage: ./install-theme.sh [options]

Installs only the mauveine oh-my-zsh theme:
  $SRC
  -> $DST

  -n, --dry-run           Show what would happen without changing anything
      --copy              Copy the theme instead of symlinking it
      --install-oh-my-zsh Clone oh-my-zsh first if it is missing
      --uninstall         Remove the theme link/copy installed by this script
  -h, --help              Show this help

Existing files at the destination are backed up to
$HOME/.mauveine-backup-<timestamp>/ before being replaced.
After installing, make sure your ~/.zshrc sets: ZSH_THEME="mauveine"

Environment overrides:
  OMZ_DIR     oh-my-zsh location (default: ~/.oh-my-zsh)
  ZSH_CUSTOM  oh-my-zsh custom dir (default: \$OMZ_DIR/custom)
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=1 ;;
        --copy) COPY=1 ;;
        --install-oh-my-zsh) INSTALL_OMZ=1 ;;
        --uninstall) UNINSTALL=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Unknown option: $1 (try --help)" ;;
    esac
    shift
done

[ -f "$SRC" ] || die "theme file not found: $SRC"

# --- uninstall ---------------------------------------------------------------
if [ "$UNINSTALL" = 1 ]; then
    if [ -L "$DST" ] && [ "$(readlink -f "$DST")" = "$(readlink -f "$SRC")" ]; then
        if [ "$DRY_RUN" = 1 ]; then
            log "remove  $DST"
        else
            rm "$DST"
            log "remove  $DST"
        fi
    elif [ -f "$DST" ] && cmp -s "$DST" "$SRC"; then
        # A copy identical to the theme in this repo: safe to remove.
        if [ "$DRY_RUN" = 1 ]; then
            log "remove  $DST (copy of this theme)"
        else
            rm "$DST"
            log "remove  $DST (copy of this theme)"
        fi
    elif [ -e "$DST" ] || [ -L "$DST" ]; then
        die "refusing to remove $DST: it was not installed by this script (backups live in ~/.mauveine-backup-*/ if you made one)"
    else
        log "ok      $DST (not installed)"
    fi
    exit 0
fi

# --- oh-my-zsh must exist (clone first if asked) ----------------------------
if [ ! -f "$OMZ_DIR/oh-my-zsh.sh" ]; then
    if [ "$INSTALL_OMZ" = 1 ]; then
        if [ -d "$OMZ_DIR" ] && [ -n "$(ls -A "$OMZ_DIR" 2>/dev/null)" ]; then
            die "$OMZ_DIR exists but is not an oh-my-zsh checkout (no oh-my-zsh.sh); move it aside and re-run, or clone oh-my-zsh manually"
        fi
        log "Installing oh-my-zsh"
        if [ "$DRY_RUN" = 1 ]; then
            echo "   git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git $OMZ_DIR"
        else
            git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$OMZ_DIR"
        fi
    else
        warn "oh-my-zsh not found at $OMZ_DIR"
        warn "clone it first (git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git $OMZ_DIR)"
        warn "or re-run with --install-oh-my-zsh"
        die "theme not installed"
    fi
fi

[ "$DRY_RUN" = 1 ] && warn "dry run: nothing will be changed"

log "Theme source: $SRC"
log "Destination:  $DST"

# --- link/copy the theme, backing up whatever is in the way ------------------
if [ -L "$DST" ] && [ "$(readlink -f "$DST")" = "$(readlink -f "$SRC")" ]; then
    log "ok      $DST"
elif [ "$COPY" = 1 ] && [ -f "$DST" ] && cmp -s "$SRC" "$DST"; then
    log "ok      $DST"
else
    if [ -e "$DST" ] || [ -L "$DST" ]; then
        b="$BACKUP_DIR/mauveine.zsh-theme"
        if [ "$DRY_RUN" = 1 ]; then
            log "backup  $DST -> $b"
        else
            mkdir -p "$BACKUP_DIR"
            mv "$DST" "$b"
            log "backup  $DST -> $b"
        fi
    fi

    if [ "$DRY_RUN" = 1 ]; then
        if [ "$COPY" = 1 ]; then
            log "copy    $DST <- $SRC"
        else
            log "link    $DST -> $SRC"
        fi
    else
        mkdir -p "$(dirname "$DST")"
        if [ "$COPY" = 1 ]; then
            cp "$SRC" "$DST"
            log "copy    $DST"
        else
            ln -s "$SRC" "$DST"
            log "link    $DST"
        fi
    fi
fi

# --- hint (read-only) if the theme is not selected in ~/.zshrc ---------------
if [ -f "$HOME/.zshrc" ] && ! grep -qE '^[[:space:]]*ZSH_THEME=["'"'"']?mauveine["'"'"']?' "$HOME/.zshrc"; then
    warn "note: ~/.zshrc does not set ZSH_THEME=\"mauveine\" yet — add it to enable this theme"
fi

log "Done. Start a new shell (or run: exec zsh) to see the mauveine prompt."
