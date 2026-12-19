#!/usr/bin/env bash

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.opencode/bin:/usr/local/go/bin:$PATH"

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

has_gnome_session() {
  has_cmd gsettings && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]
}

install_pkgs() {
  local missing=() pkg
  for pkg in "$@"; do
    rpm -q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
  done
  if [ "${#missing[@]}" -gt 0 ]; then
    sudo dnf install -y "${missing[@]}"
  fi
}
