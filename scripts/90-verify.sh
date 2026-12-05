#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 90: Verify installation"

PASS="${GREEN}PASS${NC}"; FAIL="${RED}FAIL${NC}"; WARN="${YELLOW}WARN${NC}"
result() { printf "  %-40s %b\n" "$1" "$2" | tee -a "$LOG_FILE"; }

echo ""
echo "════════ Health Check ════════"

# 1. Neovim version
nvim_ver="$(nvim --version 2>/dev/null | head -1 || echo "")"
if echo "$nvim_ver" | grep -qE 'v0\.(1[1-9]|[2-9][0-9])'; then
    result "Neovim version ($nvim_ver)" "$PASS"
else
    result "Neovim 0.11.2+ required ($nvim_ver)" "$FAIL"
fi

# 2. Config symlink
if [[ -L "$HOME/.config/nvim" ]]; then
    target="$(readlink -f "$HOME/.config/nvim")"
    result "~/.config/nvim symlink → $target" "$PASS"
else
    result "~/.config/nvim symlink" "$FAIL"
fi

# 3. lazy.nvim installed
if [[ -d "$HOME/.local/share/nvim/lazy/lazy.nvim" ]]; then
    result "lazy.nvim installed" "$PASS"
else
    result "lazy.nvim installed" "$FAIL"
fi

# 4. LazyVim installed
if [[ -d "$HOME/.local/share/nvim/lazy/LazyVim" ]]; then
    result "LazyVim installed" "$PASS"
else
    result "LazyVim installed" "$FAIL"
fi

# 5. Claude Code on PATH
if command -v claude &>/dev/null; then
    result "claude on PATH ($(claude --version 2>/dev/null | head -1))" "$PASS"
else
    result "claude on PATH" "$FAIL"
fi

# 6. Nerd Font
if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd"; then
    result "JetBrainsMono Nerd Font installed" "$PASS"
else
    result "JetBrainsMono Nerd Font installed" "$WARN"
fi

# 7. Launcher
if [[ -x "$HOME/.local/bin/nvim-ide" ]]; then
    result "~/.local/bin/nvim-ide executable" "$PASS"
else
    result "~/.local/bin/nvim-ide executable" "$FAIL"
fi

# 8. Desktop entry
if [[ -f "$HOME/.local/share/applications/nvim-ide.desktop" ]]; then
    result "nvim-ide.desktop installed" "$PASS"
else
    result "nvim-ide.desktop installed" "$WARN"
fi

# 9. GNOME keybinding
if gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null \
        | grep -q "neovim-ide"; then
    result "GNOME Super+Shift+N keybinding registered" "$PASS"
else
    result "GNOME Super+Shift+N keybinding registered" "$WARN"
fi

# 10. Key Mason tools
mason_bin="$HOME/.local/share/nvim/mason/bin"
for tool in rust-analyzer clangd vtsls basedpyright gopls codelldb debugpy; do
    if [[ -x "$mason_bin/$tool" ]] || command -v "$tool" &>/dev/null; then
        result "Mason tool: $tool" "$PASS"
    else
        result "Mason tool: $tool" "$WARN"
    fi
done

# 11. Treesitter parsers (a sample)
parser_dir="$HOME/.local/share/nvim/lazy/nvim-treesitter/parser"
if [[ ! -d "$parser_dir" ]]; then
    parser_dir="$HOME/.local/share/nvim/site/parser"
fi
for lang in rust python typescript go; do
    if find "$parser_dir" -name "${lang}.so" 2>/dev/null | grep -q .; then
        result "Treesitter parser: $lang" "$PASS"
    else
        result "Treesitter parser: $lang" "$WARN"
    fi
done

# 12. Full health check
info ""
info "Running ':checkhealth' — writing to /tmp/nvim-health.txt ..."
nvim --headless "+checkhealth" "+w! /tmp/nvim-health.txt" +qa 2>/dev/null || true
error_count="$(grep -c "ERROR" /tmp/nvim-health.txt 2>/dev/null || echo 0)"
warn_count="$(grep -c "WARNING" /tmp/nvim-health.txt 2>/dev/null || echo 0)"
if [[ "$error_count" -eq 0 ]]; then
    result "checkhealth errors: 0" "$PASS"
else
    result "checkhealth errors: $error_count — see /tmp/nvim-health.txt" "$FAIL"
fi
result "checkhealth warnings: $warn_count (some are expected)" "$WARN"

echo ""
info "Full health report: /tmp/nvim-health.txt"
info "Full install log:   $LOG_FILE"
