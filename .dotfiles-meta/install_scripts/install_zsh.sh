#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
source "$SCRIPT_DIR/utils.sh"

install_pkgs zsh

git_sync() {
  local repo="$1" dir="$2"
  if [ -d "$dir/.git" ]; then
    git -C "$dir" pull --ff-only
  else
    git clone --depth=1 "$repo" "$dir"
  fi
}

omz="$HOME/.oh-my-zsh"
custom="${ZSH_CUSTOM:-$omz/custom}"
git_sync https://github.com/ohmyzsh/ohmyzsh.git "$omz"
git_sync https://github.com/zsh-users/zsh-autosuggestions.git "$custom/plugins/zsh-autosuggestions"
git_sync https://github.com/fdellwing/zsh-bat.git "$custom/plugins/zsh-bat"

[ "${CI:-false}" = "true" ] && exit 0

user="${SUDO_USER:-${USER:-$(id -un)}}"
[ "$user" = "root" ] && exit 0

zsh_bin="$(command -v zsh)"
zsh_real="$(readlink -f "$zsh_bin")"
current_shell="$(getent passwd "$user" | cut -d: -f7)"
[ "$(readlink -f "$current_shell")" = "$zsh_real" ] && exit 0

if ! grep -qxF "$zsh_bin" /etc/shells && ! grep -qxF "$zsh_real" /etc/shells; then
  echo "$zsh_bin is not in /etc/shells" >&2
  exit 1
fi

sudo usermod --shell "$zsh_bin" "$user"
