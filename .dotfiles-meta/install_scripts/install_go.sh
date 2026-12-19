#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs curl
latest="$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -n1)"
[ -n "$latest" ] || { echo "Couldn't determine latest Go version" >&2; exit 1; }

if has_cmd go && [ "$(go version | awk '{print $3}')" = "$latest" ]; then
  echo "Go $latest already installed"
  exit 0
fi

case "$(uname -m)" in
  x86_64) goarch=amd64 ;;
  aarch64) goarch=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://go.dev/dl/${latest}.linux-${goarch}.tar.gz" -o "$tmp/go.tar.gz"
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf "$tmp/go.tar.gz"
