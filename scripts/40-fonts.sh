#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 40: Fonts"

if is_installed ttf-jetbrains-mono-nerd; then
    info "ttf-jetbrains-mono-nerd already installed."
else
    warn "ttf-jetbrains-mono-nerd not installed — run step 10 first."
fi

info "Refreshing font cache..."
dry_run "fc-cache -f" fc-cache -f

if fc-list | grep -qi "JetBrainsMono Nerd"; then
    info "JetBrainsMono Nerd Font found in font cache. ✓"
else
    warn "JetBrainsMono Nerd Font not found in font cache after fc-cache -f. Try logging out and back in."
fi

info ""
info "┌─────────────────────────────────────────────────────────────┐"
info "│  MANUAL STEP: Set terminal font to 'JetBrainsMono Nerd Font'│"
info "│  In kgx (GNOME Console): open Preferences → Text → Font      │"
info "└─────────────────────────────────────────────────────────────┘"
info ""
info "Without this font, icons in the file tree and statusline will show as boxes."
