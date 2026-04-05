#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -t 1 ]]; then
  C_RESET='\033[0m'
  C_MUTED='\033[90m'
  C_BLUE='\033[34m'
  C_YELLOW='\033[33m'
  C_GREEN='\033[32m'
else
  C_RESET=''
  C_MUTED=''
  C_BLUE=''
  C_YELLOW=''
  C_GREEN=''
fi

if [[ -f "$ROOT_DIR/.env" ]]; then
  # shellcheck disable=SC1091
  source "$ROOT_DIR/.env"
elif [[ -f "$ROOT_DIR/.env.example" ]]; then
  # shellcheck disable=SC1091
  source "$ROOT_DIR/.env.example"
fi

log() {
  printf '%b[bootstrap]%b %s\n' "$C_BLUE" "$C_RESET" "$*"
}

warn() {
  printf '%b[bootstrap][warn]%b %s\n' "$C_YELLOW" "$C_RESET" "$*"
}

ok() {
  printf '%b[bootstrap][ok]%b %s\n' "$C_GREEN" "$C_RESET" "$*"
}

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

is_true() {
  local val="${1:-false}"
  [[ "$val" == "true" || "$val" == "1" || "$val" == "yes" ]]
}

apt_install_if_missing() {
  local missing=()
  local pkg
  for pkg in "$@"; do
    if ! dpkg -s "$pkg" >/dev/null 2>&1; then
      missing+=("$pkg")
    fi
  done

  if (( ${#missing[@]} > 0 )); then
    log "Installing apt packages: ${missing[*]}"
    sudo apt-get install -y "${missing[@]}"
  else
    log "All requested apt packages already installed."
  fi
}

ensure_flatpak_remote() {
  if ! have_cmd flatpak; then
    warn "flatpak is not installed; cannot add remote"
    return 1
  fi

  if ! flatpak remotes --columns=name | grep -qx flathub; then
    log "Adding flathub remote"
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  fi
}
