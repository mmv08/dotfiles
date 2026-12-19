#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

# Native Claude Code binary auto-updates in the background
if [ -x "$HOME/.local/bin/claude" ]; then
  "$HOME/.local/bin/claude" update || true
  exit 0
fi

install_pkgs curl
curl -fsSL https://claude.ai/install.sh | bash
