#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 30: Link Neovim config"

NVIM_CONFIG="$HOME/.config/nvim"
NVIM_DATA="$HOME/.local/share/nvim"
NVIM_STATE="$HOME/.local/state/nvim"
NVIM_CACHE="$HOME/.cache/nvim"

# Back up the config dir (never delete; it may contain hand-crafted Lua)
backup "$NVIM_CONFIG"

# Delete or move aside the data/state/cache dirs (stale plugin data breaks LazyVim)
for dir in "$NVIM_DATA" "$NVIM_STATE" "$NVIM_CACHE"; do
    if [[ -e "$dir" ]]; then
        if [[ "${DRY_RUN:-false}" == "true" ]]; then
            info "[DRY RUN] Would remove $dir"
        elif ask "Delete $dir (old plugin/state/cache data)?"; then
            rm -rf "$dir"
            info "Deleted: $dir"
        fi
    fi
done

# Create the symlink: ~/.config/nvim → <repo>/nvim
if [[ "${DRY_RUN:-false}" == "true" ]]; then
    info "[DRY RUN] Would symlink: $NVIM_CONFIG → $REPO_DIR/nvim"
else
    ln -sf "$REPO_DIR/nvim" "$NVIM_CONFIG"
    info "Symlinked: $NVIM_CONFIG → $REPO_DIR/nvim"
fi
