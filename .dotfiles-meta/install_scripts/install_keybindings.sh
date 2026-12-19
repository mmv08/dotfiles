#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

has_gnome_session || { echo "No GNOME session; skipping keybindings"; exit 0; }

gsettings set org.gnome.desktop.wm.keybindings switch-input-source "['<Control>space']"
gsettings set org.gnome.desktop.wm.keybindings switch-input-source-backward "['<Shift><Control>space']"

if has_cmd ulauncher; then
  schema="org.gnome.settings-daemon.plugins.media-keys"
  kb_path="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ulauncher/"
  current="$(gsettings get "$schema" custom-keybindings)"
  current="${current#@as }"

  if [[ "$current" != *"$kb_path"* ]]; then
    updated="['$kb_path']"
    [[ "$current" != "[]" ]] && updated="${current%]}, '$kb_path']"
    gsettings set "$schema" custom-keybindings "$updated"
  fi

  gsettings set "$schema.custom-keybinding:$kb_path" name 'ulauncher'
  gsettings set "$schema.custom-keybinding:$kb_path" command 'ulauncher-toggle'
  gsettings set "$schema.custom-keybinding:$kb_path" binding '<Super>space'
fi
