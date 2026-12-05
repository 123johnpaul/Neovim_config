#!/usr/bin/env bash
# Shared helpers — sourced by every step script.
# REPO_DIR, LOG_FILE, YES, DRY_RUN are set by install.sh and exported.

set -euo pipefail

REPO_DIR="${REPO_DIR:-"$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"}"
LOG_FILE="${LOG_FILE:-"${HOME}/.cache/neovim_config-install.log"}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'

log()   { echo "[$(date '+%H:%M:%S')] $*" >> "$LOG_FILE"; }
info()  { echo -e "${GREEN}[INFO]${NC}  $*" | tee -a "$LOG_FILE"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*" | tee -a "$LOG_FILE"; }
error() { echo -e "${RED}[ERROR]${NC} $*" | tee -a "$LOG_FILE"; }

header() {
    local line; line="$(printf '═%.0s' {1..50})"
    echo -e "\n${BLUE}${line}${NC}"  | tee -a "$LOG_FILE"
    echo -e "${BLUE}  $*${NC}"       | tee -a "$LOG_FILE"
    echo -e "${BLUE}${line}${NC}\n"  | tee -a "$LOG_FILE"
}

# ask "Question?" — returns 0 (yes) or 1 (no); skips prompt when YES=true
ask() {
    local prompt="$1"
    if [[ "${YES:-false}" == "true" ]]; then
        info "Auto-yes: $prompt"
        return 0
    fi
    read -r -p "$(echo -e "${YELLOW}?${NC} $prompt [y/N] ")" _resp
    [[ "$_resp" =~ ^[Yy] ]]
}

# backup <path> — renames with timestamp; no-op if path is already the right symlink
backup() {
    local src="$1"
    local ts; ts="$(date '+%Y%m%d-%H%M%S')"
    if [[ -L "$src" ]]; then
        local target; target="$(readlink -f "$src" 2>/dev/null || true)"
        if [[ "$target" == "$REPO_DIR/nvim" ]]; then
            info "Symlink $src already points to repo, skipping backup."
            return 0
        fi
    fi
    if [[ -e "$src" ]]; then
        mv "$src" "${src}.bak-${ts}"
        info "Backed up: $src → ${src}.bak-${ts}"
    fi
}

# link <src> <dest> — backs up dest, then creates symlink
link() {
    local src="$1" dest="$2"
    backup "$dest"
    ln -sf "$src" "$dest"
    info "Linked: $dest → $src"
}

is_installed() { pacman -Q "$1" &>/dev/null; }

# dry_run <description> <cmd...>
dry_run() {
    local desc="$1"; shift
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: $* ($desc)"
    else
        log "Running: $* ($desc)"
        "$@"
    fi
}
