#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

# Antigravity CLI (self-updates automatically in the background)
if ! has_cmd agy; then
  install_pkgs curl
  script="$(curl -fsSL https://antigravity.google/cli/install.sh)"
  patched="$(printf '%s\n' "$script" | sed 's|"$BINARY_PATH" install|"$BINARY_PATH" install --skip-path|g')"
  if [ "$script" = "$patched" ]; then
    echo "Antigravity CLI installer changed; could not inject --skip-path" >&2
    exit 1
  fi
  printf '%s\n' "$patched" | bash
fi

# Antigravity desktop app via Snap (auto-updates via snapd)
if [ "${CI:-false}" = "true" ] || [ ! -d /run/systemd/system ]; then
  echo "Skipping Antigravity Snap installation (systemd/snapd not available)"
  exit 0
fi

install_pkgs snapd
sudo systemctl enable --now snapd.socket
[ -e /snap ] || sudo ln -s /var/lib/snapd/snap /snap
sudo snap wait system seed.loaded

if snap list antigravity >/dev/null 2>&1; then
  sudo snap refresh antigravity
else
  sudo snap install antigravity --classic
fi
