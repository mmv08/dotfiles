#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs curl
export FOUNDRY_DIR="$HOME/.foundry"

if [ ! -x "$FOUNDRY_DIR/bin/foundryup" ]; then
  curl -fsSL https://foundry.paradigm.xyz | sh -s -- -y
fi

"$FOUNDRY_DIR/bin/foundryup"
