#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

install_vscode() {
  if have_cmd code; then
    log "VS Code already installed"
    return
  fi

  log "Installing VS Code"
  sudo install -m 0755 -d /etc/apt/keyrings
  if [[ ! -f /etc/apt/keyrings/microsoft.gpg ]]; then
    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > /tmp/microsoft.gpg
    sudo install -m 0644 /tmp/microsoft.gpg /etc/apt/keyrings/microsoft.gpg
    rm -f /tmp/microsoft.gpg
  fi

  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | \
    sudo tee /etc/apt/sources.list.d/vscode.list >/dev/null

  sudo apt-get update -y
  sudo apt-get install -y code
}

install_flatpak_app_if_missing() {
  local app_id="$1"
  local label="$2"

  if flatpak info "$app_id" >/dev/null 2>&1; then
    log "$label already installed ($app_id)"
  else
    log "Installing $label ($app_id)"
    flatpak install -y flathub "$app_id"
  fi
}

if is_true "${INSTALL_VSCODE:-true}"; then
  install_vscode
else
  log "Skipping VS Code (INSTALL_VSCODE=false)"
fi

if is_true "${INSTALL_GHOSTTY:-true}" || is_true "${INSTALL_ZEN_BROWSER:-true}"; then
  ensure_flatpak_remote
fi

if is_true "${INSTALL_GHOSTTY:-true}"; then
  install_flatpak_app_if_missing com.mitchellh.ghostty Ghostty
else
  log "Skipping Ghostty (INSTALL_GHOSTTY=false)"
fi

if is_true "${INSTALL_ZEN_BROWSER:-true}"; then
  install_flatpak_app_if_missing app.zen_browser.zen "Zen Browser"
else
  log "Skipping Zen Browser (INSTALL_ZEN_BROWSER=false)"
fi
