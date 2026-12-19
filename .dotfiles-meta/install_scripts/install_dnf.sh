#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
mapfile -t packages < <(grep -Ev '^\s*($|#)' "$SCRIPT_DIR/dnf-packages.txt")

sudo dnf upgrade --refresh -y
sudo dnf group install -y c-development development-tools
sudo dnf install -y "${packages[@]}"
