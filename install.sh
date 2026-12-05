#!/usr/bin/env bash
# install.sh — one command to set up the full Neovim IDE on Arch Linux + GNOME
# Usage: ./install.sh [--yes] [--dry-run] [--only <step>] [--skip <step>] [--help]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$HOME/.cache/neovim_config-install.log"
export REPO_DIR LOG_FILE

# ── Flags ────────────────────────────────────────────────────────────────
YES=false; DRY_RUN=false; ONLY=""; SKIP=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --yes)      YES=true ;;
        --dry-run)  DRY_RUN=true ;;
        --only)     ONLY="${2:-}"; shift ;;
        --skip)     SKIP="${2:-}"; shift ;;
        --help)
            cat <<'HELP'
install.sh — Neovim IDE setup for Arch Linux + GNOME

Usage: ./install.sh [OPTIONS]

Options:
  --yes           Non-interactive mode (auto-yes to all questions)
  --dry-run       Print what would happen without changing anything
  --only <step>   Run only one step: packages|toolchains|nvim-config|fonts|gnome|claude|bootstrap|verify
  --skip <step>   Skip one step (use the same names as --only)
  --help          Show this help

Steps run in order:
  packages    — Install Arch packages via pacman
  toolchains  — rustup, npm prefix, PATH additions to ~/.zshrc
  nvim-config — Back up old config, symlink ./nvim to ~/.config/nvim
  fonts       — fc-cache, font check
  gnome       — Launcher, desktop entry, Super+Shift+N keybinding
  claude      — Claude Code check / install
  bootstrap   — Headless plugin sync, treesitter parsers, Mason tools
  verify      — Health check table

On a fresh machine:
  git clone <repo> ~/Neovim_config && cd ~/Neovim_config && ./install.sh
HELP
            exit 0 ;;
        *) echo "Unknown flag: $1  (try --help)"; exit 1 ;;
    esac
    shift
done
export YES DRY_RUN

# ── Safety checks ────────────────────────────────────────────────────────
if [[ $EUID -eq 0 ]]; then
    echo "ERROR: Do not run install.sh as root. Run as your normal user."
    exit 1
fi

if [[ ! -f /etc/arch-release ]]; then
    echo "ERROR: This installer requires Arch Linux (/etc/arch-release missing)."
    exit 1
fi

# ── Setup ────────────────────────────────────────────────────────────────
mkdir -p "$(dirname "$LOG_FILE")"
echo "" >> "$LOG_FILE"
echo "════════ install.sh started at $(date) ════════" >> "$LOG_FILE"

source "$REPO_DIR/scripts/lib.sh"

# ── Step runner ──────────────────────────────────────────────────────────
run_step() {
    local name="$1" script="$2"
    if [[ -n "$ONLY" && "$ONLY" != "$name" ]]; then
        return 0
    fi
    if [[ -n "$SKIP" && "$SKIP" == "$name" ]]; then
        warn "Skipping step: $name"
        return 0
    fi
    bash "$REPO_DIR/scripts/$script"
}

# ── Run all steps ────────────────────────────────────────────────────────
run_step packages    10-packages.sh
run_step toolchains  20-toolchains.sh
run_step nvim-config 30-nvim-config.sh
run_step fonts       40-fonts.sh
run_step gnome       50-gnome.sh
run_step claude      60-claude-code.sh
run_step bootstrap   70-nvim-bootstrap.sh
run_step verify      90-verify.sh

# ── Summary ──────────────────────────────────────────────────────────────
info ""
info "╔══════════════════════════════════════════════════════════════╗"
info "║  Installation complete!                                       ║"
info "║                                                               ║"
info "║  Manual steps remaining:                                      ║"
info "║  1. Run 'claude' to log in (browser prompt)                  ║"
info "║  2. Set terminal font to 'JetBrainsMono Nerd Font' in kgx    ║"
info "║  3. Log out/in if Super+Shift+N keybinding doesn't fire      ║"
info "║                                                               ║"
info "║  Open Neovim with: nvim-ide   or   Super+Shift+N             ║"
info "║  Full log: $LOG_FILE"
info "╚══════════════════════════════════════════════════════════════╝"
