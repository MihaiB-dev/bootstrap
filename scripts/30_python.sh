#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

if ! is_true "${INSTALL_PYTHON:-true}"; then
  log "Skipping Python tooling (INSTALL_PYTHON=false)"
  exit 0
fi

apt_install_if_missing python3 python3-venv python3-pip pipx

if ! have_cmd pipx; then
  warn "pipx not found after install; skipping pipx package setup"
  exit 0
fi

if [[ -d "$HOME/.local/bin" ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

log "Ensuring pipx path"
pipx ensurepath >/dev/null 2>&1 || true

if ! have_cmd black; then
  log "Installing useful Python CLI tools via pipx"
  pipx install black || true
fi

if ! have_cmd ruff; then
  pipx install ruff || true
fi

if ! have_cmd poetry; then
  pipx install poetry || true
fi

log "Python tooling setup complete"
