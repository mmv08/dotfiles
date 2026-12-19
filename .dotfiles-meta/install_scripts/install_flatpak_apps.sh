#!/usr/bin/env bash
set -euo pipefail

if [ "${CI:-false}" = "true" ]; then
  echo "Skipping Flatpak apps in CI"
  exit 0
fi

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs flatpak
mapfile -t apps < <(grep -Ev '^\s*($|#)' "$SCRIPT_DIR/flatpak-apps.txt")
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install -y --or-update flathub "${apps[@]}"
