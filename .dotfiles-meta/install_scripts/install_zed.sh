#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

has_cmd zed && exit 0
install_pkgs curl
curl -fsSL https://zed.dev/install.sh | sh
