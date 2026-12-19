#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

# Installing the official RPM configures OpenAI's signed DNF repo (upgraded by install_dnf.sh)
rpm -q chatgpt >/dev/null 2>&1 && exit 0

arch="$(uname -m)"
case "$arch" in
  x86_64|aarch64) ;;
  *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac

install_pkgs curl
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.${arch}.rpm" -o "$tmp/chatgpt.${arch}.rpm"
sudo dnf install -y "$tmp/chatgpt.${arch}.rpm"
