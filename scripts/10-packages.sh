#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 10: Arch packages"

# Read package list (skip comments and blank lines)
PKGS=()
while IFS= read -r line; do
    line="${line%%#*}"          # strip inline comments
    line="${line//[[:space:]]/}" # strip whitespace
    [[ -z "$line" ]] && continue
    PKGS+=("$line")
done < "$REPO_DIR/packages/pacman.txt"

# Filter to only what's missing
missing=()
for pkg in "${PKGS[@]}"; do
    is_installed "$pkg" || missing+=("$pkg")
done

if [[ ${#missing[@]} -eq 0 ]]; then
    info "All packages already installed."
    exit 0
fi

info "Packages to install: ${missing[*]}"

if [[ "${DRY_RUN:-false}" == "true" ]]; then
    info "[DRY RUN] Would run: sudo pacman -Syu && sudo pacman -S --needed ${missing[*]}"
    exit 0
fi

if ask "Run 'sudo pacman -Syu' (full system upgrade) first? Recommended on Arch."; then
    info "Running system upgrade..."
    sudo pacman -Syu
fi

info "Installing missing packages..."
sudo pacman -S --needed "${missing[@]}"
info "Package installation complete."
