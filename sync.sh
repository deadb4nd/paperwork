#!/usr/bin/env bash
set -euo pipefail

# paperwork sync helper
# Usage:
#   ./sync.sh           # git pull --rebase (symlinked install means this is enough)
#   ./sync.sh --install # also re-run install (safe to re-run anytime)
#   ./sync.sh --push    # commit+push local changes from this machine

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

case "${1:-}" in
  --push)
    shift || true
    msg="${1:-chore: sync dotfiles $(date -u +%Y-%m-%d)}"
    git add -A
    if git diff --cached --quiet; then
      echo "Nothing to commit."
      exit 0
    fi
    git commit -m "$msg"
    git push origin main
    ;;
  --install)
    git pull --rebase origin main
    ./install.sh
    ;;
  ""|--pull)
    git pull --rebase origin main
    echo "Up to date. (symlinked install: no copy step needed)"
    ;;
  -h|--help)
    sed -n '2,12p' "$0"
    ;;
  *)
    echo "Unknown arg: $1" >&2
    echo "Use --pull (default), --install, or --push [message]" >&2
    exit 1
    ;;
esac
