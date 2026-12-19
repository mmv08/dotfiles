#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs curl unzip gnome-extensions-app gnome-shell-extension-dash-to-dock gnome-shell-extension-appindicator

ext_base="$HOME/.local/share/gnome-shell/extensions"
declare -A manual_exts=(
  ["tactile@lundal.io"]="https://extensions.gnome.org/extension-data/tactilelundal.io.v34.shell-extension.zip"
  ["monitor@astraext.github.io"]="https://extensions.gnome.org/extension-data/monitorastraext.github.io.v35.shell-extension.zip"
)

if has_cmd gnome-extensions; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  for uuid in "${!manual_exts[@]}"; do
    if [ ! -d "$ext_base/$uuid" ]; then
      curl -fsSL "${manual_exts[$uuid]}" -o "$tmp/$uuid.zip"
      mkdir -p "$ext_base/$uuid"
      unzip -q "$tmp/$uuid.zip" -d "$ext_base/$uuid"
    fi
  done
fi

has_gnome_session || { echo "No GNOME session; skipping extension activation and gsettings"; exit 0; }

if has_cmd gnome-extensions; then
  for uuid in \
    dash-to-dock@micxgx.gmail.com \
    appindicatorsupport@rgcjonas.gmail.com \
    tactile@lundal.io \
    monitor@astraext.github.io; do
    gnome-extensions enable "$uuid" 2>/dev/null || echo "Warning: could not enable $uuid (re-login may be required)"
  done
fi

gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'
gsettings set org.gnome.desktop.interface enable-hot-corners false
