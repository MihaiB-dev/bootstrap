#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

GHOSTTY_SRC="$ROOT_DIR/dotfiles/ghostty/config"
GHOSTTY_DST="$HOME/.config/ghostty/config"

if [[ -f "$GHOSTTY_SRC" ]]; then
  mkdir -p "$(dirname "$GHOSTTY_DST")"
  cp "$GHOSTTY_SRC" "$GHOSTTY_DST"
  log "Applied Ghostty config"
else
  log "No ghostty dotfile found at $GHOSTTY_SRC (skipping)"
fi
