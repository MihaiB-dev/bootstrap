# Linux Mint Bootstrap

General-purpose, rerunnable workstation bootstrap for Linux Mint (22.x tested), focused on software engineering and CS graduate workflows.

## What It Installs By Default

- System essentials: curl, wget, git, build tools, flatpak, gnome tweaks
- Developer stack:
  - Docker Engine + Docker Compose plugin
  - Python tooling (venv, pipx)
  - Node.js LTS + pnpm
  - Rust (rustup)
- Apps:
  - VS Code
  - Ghostty (Flatpak)
  - Zen Browser (Flatpak)

All components are controlled by toggles in `.env`.

## Quick Start

1. Clone repo.
2. Copy `.env.example` to `.env` and adjust toggles if needed.
3. Run:

```bash
bash bootstrap.sh
```

The installer prints:

- Stage-based progress with `[current/total]`
- A terminal progress bar from start to finish
- Per-stage success and elapsed time
- A run log under `logs/bootstrap-YYYYMMDD-HHMMSS.log`

## Fresh Mint Setup

```bash
sudo apt update && sudo apt install -y git
# clone this repo
cd bootstrap
cp .env.example .env
bash bootstrap.sh
```

After first run, log out and back in so Docker group changes apply.

## Layout

- `bootstrap.sh`: main entrypoint
- `scripts/00_common.sh`: shared helpers
- `scripts/10_system.sh`: apt update and core packages
- `scripts/20_docker.sh`: Docker repository + install
- `scripts/30_python.sh`: Python tooling
- `scripts/40_node.sh`: Node.js + pnpm
- `scripts/50_rust.sh`: Rust toolchain
- `scripts/60_apps.sh`: VS Code + Flatpak apps
- `scripts/70_dotfiles.sh`: optional local customizations

## Notes

- Scripts are idempotent by design.
- The bootstrap intentionally avoids storing secrets.
- You can rerun safely after changing `.env`.
