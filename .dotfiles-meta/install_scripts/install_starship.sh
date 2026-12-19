#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs curl

arch="$(uname -m)"
case "$arch" in
  x86_64|aarch64) ;;
  *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac

if has_cmd starship; then
  latest="$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/starship/starship/releases/latest)"
  latest="${latest##*/v}"
  current="$(starship --version | awk 'NR==1 {print $2}')"
  [ "$current" = "$latest" ] && exit 0
fi

curl -fsSL "https://github.com/starship/starship/releases/latest/download/starship-${arch}-unknown-linux-musl.tar.gz" \
  | sudo tar -xz --no-same-owner -C /usr/local/bin starship
sudo chmod 0755 /usr/local/bin/starship
