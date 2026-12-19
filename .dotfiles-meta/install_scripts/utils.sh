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

add_rpm_repo() {
  local file="$1" gpg_key="$2"
  [ -f "$file" ] || sudo rpm --import "$gpg_key"
  sudo tee "$file" >/dev/null
}

install_github_bin() {
  local bin="$1" repo="$2" arch latest current
  install_pkgs curl
  arch="$(uname -m)"
  case "$arch" in
    x86_64|aarch64) ;;
    *) echo "Unsupported architecture: $arch" >&2; return 1 ;;
  esac

  if has_cmd "$bin"; then
    latest="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest")"
    latest="${latest##*/v}"
    current="$("$bin" --version | awk 'NR==1 {print $2}')"
    [ "$current" = "$latest" ] && return 0
  fi

  curl -fsSL "https://github.com/$repo/releases/latest/download/${bin}-${arch}-unknown-linux-musl.tar.gz" \
    | sudo tar -xz --no-same-owner -C /usr/local/bin "$bin"
  sudo chmod 0755 "/usr/local/bin/$bin"
}
