#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

app_dir="$HOME/Applications"
appimage="$app_dir/T3-Code.AppImage"
icon="$HOME/.local/share/icons/t3code.png"
desktop_file="$HOME/.local/share/applications/t3code.desktop"

case "$(uname -m)" in
  x86_64)  asset="T3-Code-x86_64.AppImage" ;;
  aarch64) asset="T3-Code-arm64.AppImage" ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

# Run un-extracted AppImage directly so Electron's built-in auto-updater works
if [ ! -x "$appimage" ]; then
  install_pkgs curl fuse fuse-libs
  mkdir -p "$app_dir"
  curl -fsSL "https://github.com/pingdotgg/t3code/releases/latest/download/$asset" -o "$appimage"
  chmod +x "$appimage"
fi

if [ ! -f "$icon" ]; then
  install_pkgs curl
  mkdir -p "$(dirname "$icon")"
  curl -fsSL "https://raw.githubusercontent.com/pingdotgg/t3code/main/assets/prod/t3-black-web-icon-192x192.png" -o "$icon"
fi

mkdir -p "$(dirname "$desktop_file")"
cat > "$desktop_file" <<EOF
[Desktop Entry]
Name=T3 Code
Comment=Desktop app for coding agents
Exec=$appimage %U
TryExec=$appimage
Icon=$icon
Terminal=false
Type=Application
Categories=Development;
MimeType=x-scheme-handler/t3code;
StartupWMClass=com.t3tools.T3Code
EOF

has_cmd update-desktop-database && update-desktop-database "$(dirname "$desktop_file")" || true
