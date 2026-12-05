#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 20: Toolchains"

# ── Rust ──────────────────────────────────────────────────────────────────
if command -v rustup &>/dev/null; then
    if ! rustup show active-toolchain 2>/dev/null | grep -q '^stable'; then
        info "Setting rustup default toolchain to stable..."
        dry_run "rustup default stable" rustup default stable
    else
        info "rustup stable toolchain already active."
    fi
    info "Adding rust-analyzer, rust-src, clippy, rustfmt components..."
    dry_run "rustup components" rustup component add rust-analyzer rust-src clippy rustfmt
else
    warn "rustup not found — skipping Rust toolchain setup."
fi

# ── npm user prefix (never sudo npm) ─────────────────────────────────────
NPM_PREFIX="$HOME/.local"
current_prefix="$(npm config get prefix 2>/dev/null || echo "")"
if [[ "$current_prefix" != "$NPM_PREFIX" ]]; then
    info "Setting npm prefix to $NPM_PREFIX (avoids sudo npm)..."
    dry_run "npm config set prefix" npm config set prefix "$NPM_PREFIX"
fi

# neovim node provider
if ! npm list -g neovim &>/dev/null 2>&1; then
    info "Installing neovim npm package (Node provider for Neovim)..."
    dry_run "npm install -g neovim" npm install -g neovim
fi

# ── PATH additions to ~/.zshrc ────────────────────────────────────────────
ZSHRC="$HOME/.zshrc"
[[ -f "$ZSHRC" ]] || touch "$ZSHRC"

add_to_path_if_missing() {
    local entry="$1" marker="$2"
    if grep -qF "$marker" "$ZSHRC" 2>/dev/null; then
        info "PATH entry '$marker' already in $ZSHRC"
        return 0
    fi
    info "Adding '$marker' to PATH in $ZSHRC"
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would append to $ZSHRC: $entry"
        return 0
    fi
    printf '\n# Added by Neovim_config install.sh\n%s\n' "$entry" >> "$ZSHRC"
}

add_to_path_if_missing 'export PATH="$HOME/.cargo/bin:$PATH"'   '.cargo/bin'
add_to_path_if_missing 'export PATH="$HOME/go/bin:$PATH"'       'go/bin'
add_to_path_if_missing 'export PATH="$HOME/.local/bin:$PATH"'   '.local/bin'
add_to_path_if_missing 'export PATH="$HOME/.dotnet/tools:$PATH"' '.dotnet/tools'

info "Toolchain setup complete."
