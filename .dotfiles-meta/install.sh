#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="$HOME/.dotfiles-install.log"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
SCRIPTS_DIR="$SCRIPT_DIR/install_scripts"

_log() {
  local color="$1" prefix="$2" msg="$3" ts
  ts="$(date +%H:%M:%S)"
  printf '\033[%sm[%s]%s\033[0m %s\n' "$color" "$ts" "$prefix" "$msg"
  printf '[%s]%s %s\n' "$ts" "$prefix" "$msg" >> "$LOG_FILE"
}
log()     { _log '0;34' ''   "$*"; }
log_ok()  { _log '0;32' ' ✓' "$*"; }
log_err() { _log '0;31' ' ✗' "$*"; }

if [ ! -d "$HOME/.dotfiles" ]; then
  echo "Dotfiles repo not found at $HOME/.dotfiles. Run bootstrap.sh first:" >&2
  echo "  curl -fsSL https://raw.githubusercontent.com/mmv08/dotfiles/master/.dotfiles-meta/bootstrap.sh | bash" >&2
  exit 1
fi

# Run install_dnf.sh first so base packages are installed in one batch, then all remaining installers
scripts=("$SCRIPTS_DIR/install_dnf.sh")
for s in "$SCRIPTS_DIR"/install_*.sh; do
  [ "$(basename "$s")" = "install_dnf.sh" ] && continue
  scripts+=("$s")
done

if [ "$EUID" -ne 0 ] && command -v sudo >/dev/null 2>&1; then
  sudo -v
fi

printf 'Dotfiles install started at %s\n' "$(date)" > "$LOG_FILE"

succeeded=()
failed=()
total="${#scripts[@]}"
i=0

for script in "${scripts[@]}"; do
  i=$((i + 1))
  name="$(basename "$script")"
  log "[$i/$total] $name..."
  start=$(date +%s)

  printf '\n=== %s ===\n' "$name" >> "$LOG_FILE"
  set +e
  bash "$script" >> "$LOG_FILE" 2>&1
  rc=$?
  set -e

  elapsed=$(( $(date +%s) - start ))
  if [ "$rc" -eq 0 ]; then
    log_ok "$name (${elapsed}s)"
    succeeded+=("$name")
  else
    log_err "$name failed (exit $rc, ${elapsed}s)"
    failed+=("$name")
  fi
done

echo
log "Summary: ${#succeeded[@]} succeeded, ${#failed[@]} failed (log: $LOG_FILE)"
if [ "${#failed[@]}" -gt 0 ]; then
  log_err "Failed: ${failed[*]}"
  exit 1
fi
