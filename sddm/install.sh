#!/usr/bin/env bash
# Install the custom Catppuccin Mocha SDDM greeter.
# Run with: sudo bash ~/sddm-customization/install.sh
set -Eeuo pipefail

log()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; }
die()  { err "$*"; exit 1; }

trap 'err "failed (exit $?) at line $LINENO: $BASH_COMMAND"' ERR

if [[ $(id -u) -ne 0 ]]; then
  die "This script must be run as root (example: sudo bash $0)"
fi

src_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
theme_name=catppuccin-mocha-custom
theme_src="$src_dir/$theme_name"
theme_dst="/usr/share/sddm/themes/$theme_name"
conf_dst="/etc/sddm.conf.d/50-custom.conf"

[[ -f "$theme_src/Main.qml" ]] || die "Missing theme files at $theme_src (expected Main.qml)"

log "Source theme: $theme_src"
log "Install dir:  $theme_dst"
log "Config:       $conf_dst"

# Remove any previous install of this theme, then copy the staged version.
if [[ -e "$theme_dst" || -L "$theme_dst" ]]; then
  log "Removing previous install at $theme_dst"
  rm -rf -- "$theme_dst"
fi

log "Copying theme files..."
cp -a -- "$theme_src" "$theme_dst"
chmod -R a+rX -- "$theme_dst"

log "Writing SDDM config..."
install -D -m 0644 -- "$src_dir/50-custom.conf" "$conf_dst"

log "Installed files:"
printf '  %s\n' "$theme_dst" "$conf_dst"
log "Theme contents:"
find "$theme_dst" -maxdepth 2 -type f | sort | sed 's/^/  /'

cat <<EOF

Done. SDDM was NOT restarted, so your current session is untouched.
Log out (or reboot) to see the new login screen.

Rollback:
  sudo rm -rf "$theme_dst" "$conf_dst"
EOF
