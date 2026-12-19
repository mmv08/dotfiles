#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs podman podman-compose buildah skopeo

if [ -n "${XDG_RUNTIME_DIR:-}" ] && has_cmd systemctl; then
  systemctl --user enable podman.socket || true
  if systemctl --user is-system-running >/dev/null 2>&1 || systemctl --user status >/dev/null 2>&1; then
    systemctl --user start podman.socket || true
  fi
fi
