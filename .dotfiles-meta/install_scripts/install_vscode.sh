#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

repo_file="/etc/yum.repos.d/vscode.repo"
[ -f "$repo_file" ] || sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
sudo tee "$repo_file" >/dev/null <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

install_pkgs code
