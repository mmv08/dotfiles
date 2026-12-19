#!/usr/bin/env bash
set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/mmv08/dotfiles}"
DOTFILES_DIR="$HOME/.dotfiles"
DOTFILES_META="$HOME/.dotfiles-meta"

dot() { git --git-dir="$DOTFILES_DIR" --work-tree="$HOME" "$@"; }
log() { printf '[bootstrap] %s\n' "$*"; }

checkout_dotfiles() {
  local output
  if output=$(dot checkout 2>&1); then
    return 0
  fi

  local conflicts
  conflicts=$(printf '%s\n' "$output" | awk '/^\t/ { sub(/^\t/, ""); print }')
  if [ -z "$conflicts" ]; then
    printf '%s\n' "$output" >&2
    return 1
  fi

  local backup_dir="$DOTFILES_META/backups/$(date +%Y%m%d_%H%M%S)"
  log "Backing up conflicting files to $backup_dir"
  while IFS= read -r file; do
    [ -e "$HOME/$file" ] || [ -L "$HOME/$file" ] || continue
    mkdir -p "$backup_dir/$(dirname "$file")"
    mv "$HOME/$file" "$backup_dir/$file"
  done <<< "$conflicts"

  dot checkout
}

is_new=false
if [ ! -d "$DOTFILES_DIR" ]; then
  log "Cloning dotfiles repo..."
  git clone --bare "$DOTFILES_REPO" "$DOTFILES_DIR"
  is_new=true
fi

dot config --local status.showUntrackedFiles no
dot config --local remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'

if $is_new; then
  checkout_dotfiles
else
  log "Updating existing dotfiles repo..."
  dot pull --ff-only origin HEAD --quiet
fi

"$DOTFILES_META/install.sh"

# Ensure 'dot' alias is also available in bash
if [ -f "$HOME/.bashrc" ] && ! grep -q "alias dot=" "$HOME/.bashrc"; then
  printf "\nalias dot='git --git-dir=\$HOME/.dotfiles/ --work-tree=\$HOME'\n" >> "$HOME/.bashrc"
fi

log "Done. Restart your terminal or run: exec zsh"
