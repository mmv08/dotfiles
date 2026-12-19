#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

if has_cmd opencode; then
  opencode upgrade || true
  exit 0
fi
install_pkgs curl
curl -fsSL https://opencode.ai/install | bash -s -- --no-modify-path
