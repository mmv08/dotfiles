#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs curl unzip gnome-extensions-app gnome-shell-extension-dash-to-dock gnome-shell-extension-appindicator gnome-shell-extension-caffeine

ext_base="$HOME/.local/share/gnome-shell/extensions"
if has_cmd gnome-extensions; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT

  # Astra Monitor (pinned zip)
  astra_dir="$ext_base/monitor@astraext.github.io"
  if [ ! -d "$astra_dir" ]; then
    curl -fsSL "https://extensions.gnome.org/extension-data/monitorastraext.github.io.v35.shell-extension.zip" -o "$tmp/astra.zip"
    mkdir -p "$astra_dir"
    unzip -q "$tmp/astra.zip" -d "$astra_dir"
  fi

  # Gnomeethyst (always update cleanly from latest GitHub release)
  gnomeethyst_dir="$ext_base/gnomeethyst@local"
  curl -fsSL "https://github.com/mmv08/gnomeethyst/releases/latest/download/gnomeethyst@local.shell-extension.zip" -o "$tmp/gnomeethyst.zip"
  rm -rf "$gnomeethyst_dir"
  mkdir -p "$gnomeethyst_dir"
  unzip -q "$tmp/gnomeethyst.zip" -d "$gnomeethyst_dir"
fi

has_gnome_session || { echo "No GNOME session; skipping extension activation and gsettings"; exit 0; }

if has_cmd gnome-extensions; then
  for uuid in \
    dash-to-dock@micxgx.gmail.com \
    appindicatorsupport@rgcjonas.gmail.com \
    caffeine@patapon.info \
    monitor@astraext.github.io \
    gnomeethyst@local; do
    gnome-extensions enable "$uuid" 2>/dev/null || echo "Warning: could not enable $uuid (re-login may be required)"
  done
fi

gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'
gsettings set org.gnome.desktop.interface enable-hot-corners false
