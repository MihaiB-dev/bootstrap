#!/usr/bin/env bash
set -euo pipefail

# shellcheck disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/00_common.sh"

if ! is_true "${INSTALL_SYSTEM:-true}"; then
  log "Skipping system packages (INSTALL_SYSTEM=false)"
  exit 0
fi

log "Updating package index"
sudo apt-get update -y

if is_true "${DO_DIST_UPGRADE:-false}"; then
  log "Running dist-upgrade"
  sudo apt-get dist-upgrade -y
fi

apt_install_if_missing \
  ca-certificates \
  curl \
  wget \
  gnupg \
  lsb-release \
  apt-transport-https \
  software-properties-common \
  git \
  build-essential \
  unzip \
  zip \
  jq \
  htop \
  tree \
  vim \
  python3 \
  python3-venv \
  python3-pip \
  pipx \
  flatpak \
  gnome-software-plugin-flatpak \
  gnome-tweaks \
  openssh-client

if is_true "${INSTALL_LATEX:-false}"; then
  apt_install_if_missing texlive-full
fi

if is_true "${INSTALL_VIRT_TOOLS:-false}"; then
  apt_install_if_missing qemu-kvm libvirt-daemon-system virt-manager
fi

log "System setup complete"
