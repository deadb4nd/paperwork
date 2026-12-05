#!/usr/bin/env bash
set -euo pipefail

# paperwork dotfiles installer
# Usage:
#   ./install.sh            # symlink configs into place (backs up existing)
#   ./install.sh --dry-run  # show what would happen

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_ROOT="$HOME/.config-backups/paperwork-$(date +%Y%m%d-%H%M%S)"
DID_BACKUP=0

log() { printf '%s\n' "$*"; }
do_run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "[dry-run] $*"
  else
    "$@"
  fi
}

backup_if_needed() {
  local target="$1"
  if [[ -e "$target" || -L "$target" ]]; then
    # If it's already the correct symlink, nothing to do
    if [[ -L "$target" ]]; then
      local current
      current="$(readlink "$target")"
      if [[ "$current" == "$2" ]]; then
        return 1
      fi
    fi
    local rel backup
    rel="${target#$HOME/}"
    backup="$BACKUP_ROOT/$rel"
    do_run mkdir -p "$(dirname "$backup")"
    do_run mv "$target" "$backup"
    DID_BACKUP=1
    log "  backup: $target -> $backup"
  fi
  return 0
}

link_path() {
  local src="$1" dst="$2"
  if [[ ! -e "$src" ]]; then
    log "skip (missing): $src"
    return
  fi

  if [[ -L "$dst" ]]; then
    local current
    current="$(readlink "$dst")"
    if [[ "$current" == "$src" ]]; then
      log "ok   $dst"
      return
    fi
  fi

  backup_if_needed "$dst" "$src" || true
  do_run mkdir -p "$(dirname "$dst")"
  do_run ln -s "$src" "$dst"
  log "link $dst -> $src"
}

log "== paperwork install =="
log "repo:   $REPO_DIR"
log "config: $CONFIG_DIR"
if [[ "$DRY_RUN" -eq 1 ]]; then log "mode:   dry-run"; fi
log

# --- config dirs/files -> ~/.config/...
log "[config]"
for name in nvim alacritty starship.toml btop bat fastfetch tmux; do
  if [[ -e "$REPO_DIR/config/$name" ]]; then
    link_path "$REPO_DIR/config/$name" "$CONFIG_DIR/$name"
  fi
done

log
# --- dotfiles -> ~/
log "[home dotfiles]"
for name in .zshrc .tmux.conf .zprofile .profile .gitconfig .gitignore_global; do
  if [[ -e "$REPO_DIR/dotfiles/$name" ]]; then
    link_path "$REPO_DIR/dotfiles/$name" "$HOME/$name"
  fi
done

log
if [[ "$DID_BACKUP" -eq 1 ]]; then
  log "Backups saved to: $BACKUP_ROOT"
else
  log "No backups needed."
fi

log
log "Done."
log "Tip: after pulling changes on another machine, nothing else is needed (symlinks point here)."
