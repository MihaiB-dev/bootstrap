#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

if ! is_true "${INSTALL_DOCKER:-true}"; then
  log "Skipping Docker setup (INSTALL_DOCKER=false)"
  exit 0
fi

if ! have_cmd docker; then
  log "Installing Docker repository and packages"
  sudo install -m 0755 -d /etc/apt/keyrings
  if [[ ! -f /etc/apt/keyrings/docker.gpg ]]; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg
  fi

  # Linux Mint uses Ubuntu base codename exposed as UBUNTU_CODENAME.
  UBUNTU_CODENAME="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-jammy}")"

  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${UBUNTU_CODENAME} stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

  sudo apt-get update -y
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
else
  log "Docker already installed"
fi

if id -nG "$USER" | grep -qw docker; then
  log "User already in docker group"
else
  log "Adding user to docker group"
  sudo usermod -aG docker "$USER"
  warn "Log out and log back in to use Docker without sudo."
fi
