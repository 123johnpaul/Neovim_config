#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 60: Claude Code"

if command -v claude &>/dev/null; then
    version="$(claude --version 2>/dev/null || echo "unknown")"
    info "Claude Code already installed: $version — skipping install."
    info "Location: $(command -v claude)"
else
    info "Claude Code not found. Installing via official installer..."
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would run: curl -fsSL https://claude.ai/install.sh | bash"
    else
        # Official native installer; installs to ~/.local/bin/claude
        curl -fsSL https://claude.ai/install.sh | bash
    fi

    if command -v claude &>/dev/null; then
        info "Claude Code installed: $(claude --version)"
    else
        warn "claude not found on PATH after install. Add ~/.local/bin to PATH and retry."
    fi
fi

info ""
info "┌────────────────────────────────────────────────────────────┐"
info "│  MANUAL STEP: Log in to Claude Code                        │"
info "│  Run: claude                                                │"
info "│  Then follow the browser prompt to authenticate.           │"
info "└────────────────────────────────────────────────────────────┘"
