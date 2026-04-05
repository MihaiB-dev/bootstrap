#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$ROOT_DIR/logs"
mkdir -p "$LOG_DIR"
RUN_TS="$(date +%Y%m%d-%H%M%S)"
LOG_FILE="$LOG_DIR/bootstrap-$RUN_TS.log"

if [[ -t 1 ]]; then
  C_RESET='\033[0m'
  C_BOLD='\033[1m'
  C_DIM='\033[2m'
  C_BLUE='\033[34m'
  C_RED='\033[31m'
  C_GREEN='\033[32m'
else
  C_RESET=''
  C_BOLD=''
  C_DIM=''
  C_BLUE=''
  C_RED=''
  C_GREEN=''
fi

if [[ -f "$ROOT_DIR/.env" ]]; then
  # shellcheck disable=SC1091
  source "$ROOT_DIR/.env"
elif [[ -f "$ROOT_DIR/.env.example" ]]; then
  # shellcheck disable=SC1091
  source "$ROOT_DIR/.env.example"
fi

scripts=(
  "$ROOT_DIR/scripts/10_system.sh"
  "$ROOT_DIR/scripts/20_docker.sh"
  "$ROOT_DIR/scripts/30_python.sh"
  "$ROOT_DIR/scripts/40_node.sh"
  "$ROOT_DIR/scripts/50_rust.sh"
  "$ROOT_DIR/scripts/60_apps.sh"
  "$ROOT_DIR/scripts/70_dotfiles.sh"
)

step_names=(
  "System packages"
  "Docker"
  "Python tooling"
  "Node.js + pnpm"
  "Rust toolchain"
  "Applications"
  "Dotfiles"
)

draw_progress() {
  local done="$1"
  local total="$2"
  local label="$3"
  local width=34
  local filled=0
  local i
  if (( total > 0 )); then
    filled=$(( done * width / total ))
  fi

  local empty=$(( width - filled ))
  local bar_filled=""
  local bar_empty=""

  for (( i=0; i<filled; i++ )); do
    bar_filled+="#"
  done
  for (( i=0; i<empty; i++ )); do
    bar_empty+="-"
  done

  local percent=0
  if (( total > 0 )); then
    percent=$(( done * 100 / total ))
  fi

  printf '\r%b[%s%s]%b %3d%% (%d/%d) %s' "$C_BLUE" "$bar_filled" "$bar_empty" "$C_RESET" "$percent" "$done" "$total" "$label"
}

print_header() {
  printf '%b\n' "$C_BOLD"
  printf '==============================================\n'
  printf ' Linux Mint Workstation Bootstrap Installer\n'
  printf '==============================================\n'
  printf '%b' "$C_RESET"
  printf '%bLog file:%b %s\n' "$C_DIM" "$C_RESET" "$LOG_FILE"
}

run_step() {
  local index="$1"
  local script="$2"
  local label="$3"

  local total="${#scripts[@]}"
  local step_no=$(( index + 1 ))
  local start_ts
  start_ts="$(date +%s)"

  printf '\n\n%b[%d/%d]%b %b%s%b\n' "$C_BLUE" "$step_no" "$total" "$C_RESET" "$C_BOLD" "$label" "$C_RESET"
  draw_progress "$index" "$total" "$label"
  printf '\n'

  if bash "$script" >>"$LOG_FILE" 2>&1; then
    local end_ts
    local elapsed
    end_ts="$(date +%s)"
    elapsed=$(( end_ts - start_ts ))
    printf '%b[ok]%b %s completed in %ss\n' "$C_GREEN" "$C_RESET" "$label" "$elapsed"
  else
    local failed_script="${script##*/}"
    printf '%b[error]%b Step failed: %s\n' "$C_RED" "$C_RESET" "$label"
    printf '%b[hint]%b Check log: %s\n' "$C_DIM" "$C_RESET" "$LOG_FILE"
    printf '%b--- Last 25 log lines (%s) ---\n%b' "$C_DIM" "$failed_script" "$C_RESET"
    tail -n 25 "$LOG_FILE" || true
    exit 1
  fi
}

print_header

printf '%bStarting bootstrap...%b\n' "$C_DIM" "$C_RESET"
date '+Run started at %Y-%m-%d %H:%M:%S' >>"$LOG_FILE"

for i in "${!scripts[@]}"; do
  run_step "$i" "${scripts[$i]}" "${step_names[$i]}"
done

printf '\n'
draw_progress "${#scripts[@]}" "${#scripts[@]}" "Completed"
printf '\n\n'
printf '%bBootstrap completed successfully.%b\n' "$C_GREEN" "$C_RESET"
printf '%bNext:%b Re-login to apply Docker group changes if Docker was installed.\n' "$C_DIM" "$C_RESET"
printf '%bLog:%b %s\n' "$C_DIM" "$C_RESET" "$LOG_FILE"
