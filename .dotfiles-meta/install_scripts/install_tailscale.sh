#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

repo_file="/etc/yum.repos.d/tailscale.repo"
if [ ! -f "$repo_file" ]; then
  sudo rpm --import https://pkgs.tailscale.com/stable/fedora/repo.gpg
  sudo tee "$repo_file" >/dev/null <<'EOF'
[tailscale-stable]
name=Tailscale stable
baseurl=https://pkgs.tailscale.com/stable/fedora/$basearch
enabled=1
type=rpm
repo_gpgcheck=1
gpgcheck=1
gpgkey=https://pkgs.tailscale.com/stable/fedora/repo.gpg
EOF
fi

install_pkgs tailscale

if [ "${CI:-false}" != "true" ] && [ -d /run/systemd/system ]; then
  sudo systemctl enable --now tailscaled
fi
