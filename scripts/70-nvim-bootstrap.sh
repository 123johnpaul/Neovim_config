#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 70: Neovim bootstrap (plugins + parsers + Mason tools)"

[[ "${DRY_RUN:-false}" == "true" ]] && {
    info "[DRY RUN] Would run: headless plugin sync, treesitter install, Mason tools install"
    exit 0
}

# 1. Verify nvim version
nvim_ver="$(nvim --version | head -1)"
info "Neovim version: $nvim_ver"
if ! nvim --version | head -1 | grep -qE 'v0\.(1[1-9]|[2-9][0-9])'; then
    error "Neovim 0.11.2+ required. Found: $nvim_ver"
    exit 1
fi

# 2. Bootstrap lazy.nvim and sync all plugins
info "Syncing plugins with lazy.nvim (this downloads plugins, may take a few minutes)..."
nvim --headless "+Lazy! sync" +qa 2>&1 | tee -a "$LOG_FILE" || {
    warn "Lazy sync reported errors. Check $LOG_FILE and :Lazy for details."
}
info "Plugin sync complete."

# 3. Verify extras actually exist in the installed LazyVim and fix lazyvim.json
LAZYVIM_EXTRAS_DIR="$HOME/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/extras"
LAZYVIM_JSON="$REPO_DIR/nvim/lazyvim.json"

if [[ -d "$LAZYVIM_EXTRAS_DIR" ]]; then
    info "Verifying extras in lazyvim.json against installed LazyVim..."
    # Build a list of valid extras from the installed LazyVim
    mapfile -t valid_extras < <(
        find "$LAZYVIM_EXTRAS_DIR" -name "*.lua" | \
        sed "s|$LAZYVIM_EXTRAS_DIR/||;s|/|.|g;s|\.lua$||" | \
        sed 's/^/lazyvim.plugins.extras./' | sort
    )

    removed=()
    # Read current extras from lazyvim.json
    while IFS= read -r extra; do
        extra="${extra//\"/}"; extra="${extra//,/}"; extra="${extra// /}"
        [[ "$extra" =~ ^lazyvim\.plugins\.extras\. ]] || continue
        # Check if this extra exists
        local_path="${extra#lazyvim.plugins.extras.}"
        local_path="${local_path//.//}"
        if [[ ! -f "$LAZYVIM_EXTRAS_DIR/${local_path}.lua" ]]; then
            warn "Extra not found in installed LazyVim, removing: $extra"
            removed+=("$extra")
        fi
    done < <(python3 -c "import json,sys; d=json.load(open('$LAZYVIM_JSON')); [print(e) for e in d.get('extras',[])]" 2>/dev/null || true)

    if [[ ${#removed[@]} -gt 0 ]]; then
        info "Removing invalid extras from lazyvim.json: ${removed[*]}"
        python3 - "$LAZYVIM_JSON" "${removed[@]}" << 'EOF'
import json, sys
path = sys.argv[1]
to_remove = set(sys.argv[2:])
with open(path) as f:
    data = json.load(f)
data["extras"] = [e for e in data.get("extras", []) if e not in to_remove]
with open(path, "w") as f:
    json.dump(data, f, indent=2)
print(f"Updated {path}")
EOF
        info "Re-syncing after removing invalid extras..."
        nvim --headless "+Lazy! sync" +qa 2>&1 | tee -a "$LOG_FILE" || true
    else
        info "All extras are valid. ✓"
    fi
fi

# 4. Install treesitter parsers
info "Installing treesitter parsers..."
PARSERS="rust cpp c typescript tsx javascript java python go php c_sharp lua bash json yaml toml markdown docker sql cmake"
nvim --headless \
    "+lua vim.defer_fn(function() vim.cmd('TSInstall! $PARSERS') end, 3000)" \
    "+lua vim.defer_fn(function() vim.cmd('qa') end, 60000)" \
    2>&1 | tee -a "$LOG_FILE" || warn "Treesitter install reported errors — check :TSUpdate on first launch."
info "Treesitter parsers install triggered."

# 5. Install Mason tools (triggered by ensure_installed in plugin configs)
# LazyVim and plugin configs set ensure_installed; starting nvim lets Mason auto-install.
info "Starting Neovim to trigger Mason auto-installs (timeout: 5 minutes)..."
nvim --headless \
    "+lua vim.defer_fn(function() vim.cmd('qa') end, 300000)" \
    2>&1 | tee -a "$LOG_FILE" || warn "Mason install timeout — some tools may need to be installed manually with :MasonInstall"

info ""
info "Bootstrap complete."
info "On first interactive launch, Mason may still be installing tools in the background."
info "Run ':Mason' inside Neovim to check status."
