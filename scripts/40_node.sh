#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

if ! is_true "${INSTALL_NODE:-true}"; then
  log "Skipping Node.js setup (INSTALL_NODE=false)"
  exit 0
fi

if ! have_cmd node; then
  log "Installing Node.js LTS from NodeSource"
  curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
  sudo apt-get install -y nodejs
else
  log "Node.js already installed"
fi

if ! have_cmd pnpm; then
  log "Installing pnpm"
  sudo npm install -g pnpm
else
  log "pnpm already installed"
fi
