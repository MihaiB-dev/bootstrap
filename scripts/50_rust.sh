#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

if ! is_true "${INSTALL_RUST:-true}"; then
  log "Skipping Rust setup (INSTALL_RUST=false)"
  exit 0
fi

if [[ -x "$HOME/.cargo/bin/rustup" ]]; then
  log "Rustup already installed"
else
  log "Installing rustup and stable toolchain"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi

if [[ -x "$HOME/.cargo/bin/rustup" ]]; then
  "$HOME/.cargo/bin/rustup" default stable >/dev/null
  "$HOME/.cargo/bin/rustup" component add rustfmt clippy >/dev/null
fi

log "Rust setup complete"
