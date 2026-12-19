#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

font_dir="$HOME/.local/share/fonts"
mkdir -p "$font_dir"

if ! compgen -G "$font_dir/*Inconsolata*.[ot]tf" >/dev/null; then
  install_pkgs unzip
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Inconsolata.zip -o "$tmp/Inconsolata.zip"
  unzip -o -q "$tmp/Inconsolata.zip" -d "$font_dir"
  has_cmd fc-cache && fc-cache -f "$font_dir" >/dev/null 2>&1 || true
fi

if has_gnome_session; then
  family="Inconsolata Nerd Font"
  fc-list 2>/dev/null | grep -iq "Inconsolata Nerd Font Mono" && family="Inconsolata Nerd Font Mono"
  font="${family} ${NF_FONT_SIZE:-12}"

  gsettings set org.gnome.desktop.interface monospace-font-name "$font" || true
  if gsettings list-schemas | grep -q "org.gnome.Ptyxis"; then
    gsettings set org.gnome.Ptyxis use-system-font false || true
    gsettings set org.gnome.Ptyxis font-name "$font" || true
  fi
fi
