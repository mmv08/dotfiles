#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

bin_link="$HOME/.local/bin/jetbrains-toolbox"
[ -x "$bin_link" ] && exit 0

install_pkgs curl jq fuse fuse-libs

url="$(curl -fsSL 'https://data.services.jetbrains.com/products/releases?code=TBA&latest=true&type=release' \
  | jq -r '.TBA[0].downloads.linux.link')"
dir="$HOME/.local/share/JetBrains/Toolbox"
mkdir -p "$dir" "$HOME/.local/bin" "$HOME/.local/share/applications"

curl -fsSL "$url" | tar -xz -C "$dir" --strip-components=1
bin="$(find "$dir" -maxdepth 3 -type f -name jetbrains-toolbox -executable -print -quit)"
[ -n "$bin" ] || { echo "Could not locate jetbrains-toolbox binary" >&2; exit 1; }
ln -sf "$bin" "$bin_link"

cat > "$HOME/.local/share/applications/jetbrains-toolbox.desktop" <<EOF
[Desktop Entry]
Name=JetBrains Toolbox
Comment=Manage your JetBrains tools
Exec=$bin_link
TryExec=$bin_link
Icon=$dir/toolbox.svg
Terminal=false
Type=Application
Categories=Development;IDE;
EOF

has_cmd update-desktop-database && update-desktop-database "$HOME/.local/share/applications" || true
