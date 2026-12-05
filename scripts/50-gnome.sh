#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

header "Step 50: GNOME launcher and keybinding"

# Skip on non-GNOME desktops
if [[ "${XDG_CURRENT_DESKTOP:-}" != *GNOME* ]]; then
    warn "Not on GNOME (XDG_CURRENT_DESKTOP=$XDG_CURRENT_DESKTOP). Skipping GNOME step."
    exit 0
fi

BIN_SRC="$REPO_DIR/bin/nvim-ide"
BIN_DEST="$HOME/.local/bin/nvim-ide"
APPS_DIR="$HOME/.local/share/applications"
DESKTOP_SRC="$REPO_DIR/desktop/nvim-ide.desktop"
DESKTOP_DEST="$APPS_DIR/nvim-ide.desktop"

# ── Launcher symlink ──────────────────────────────────────────────────────
mkdir -p "$HOME/.local/bin"
if [[ "${DRY_RUN:-false}" == "true" ]]; then
    info "[DRY RUN] Would symlink: $BIN_DEST → $BIN_SRC"
elif [[ -L "$BIN_DEST" && "$(readlink "$BIN_DEST")" == "$BIN_SRC" ]]; then
    info "Launcher symlink already correct."
else
    ln -sf "$BIN_SRC" "$BIN_DEST"
    info "Installed launcher: $BIN_DEST"
fi

# ── Desktop entry ─────────────────────────────────────────────────────────
mkdir -p "$APPS_DIR"

if [[ "${DRY_RUN:-false}" == "true" ]]; then
    info "[DRY RUN] Would generate desktop entry at $DESKTOP_DEST"
else
    # Substitute __HOME__ with the real home path (~ not valid in .desktop Exec=)
    sed "s|__HOME__|${HOME}|g" "$DESKTOP_SRC" > "$DESKTOP_DEST"
    info "Generated desktop entry: $DESKTOP_DEST"
fi

if command -v desktop-file-validate &>/dev/null; then
    if desktop-file-validate "$DESKTOP_DEST" 2>/dev/null; then
        info "Desktop entry valid. ✓"
    else
        warn "Desktop entry validation failed — check $DESKTOP_DEST"
        desktop-file-validate "$DESKTOP_DEST" || true
    fi
fi

if command -v update-desktop-database &>/dev/null; then
    dry_run "update-desktop-database" update-desktop-database "$APPS_DIR"
fi

# ── GNOME keybinding (Wayland-safe, via gsettings) ────────────────────────
KB_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/neovim-ide/"
KB_SCHEMA="org.gnome.settings-daemon.plugins.media-keys"
KB_SUB_SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding"
KB_BINDING="<Super><Shift>n"

# Check Super+Shift+N isn't already claimed by something else
if gsettings list-recursively 2>/dev/null | grep -qi "${KB_BINDING}"; then
    warn "Super+Shift+N appears to be in use by another shortcut. Check gsettings."
    warn "Skipping keybinding to avoid conflict. Set it manually in GNOME Settings."
    exit 0
fi

current_list="$(gsettings get "$KB_SCHEMA" custom-keybindings 2>/dev/null || echo "@as []")"

if echo "$current_list" | grep -q "neovim-ide"; then
    info "Neovim IDE keybinding already registered."
else
    if [[ "${DRY_RUN:-false}" == "true" ]]; then
        info "[DRY RUN] Would register Super+Shift+N keybinding for Neovim IDE"
    else
        # Append our path to the existing list (never overwrite others)
        if [[ "$current_list" == "@as []" ]] || [[ "$current_list" == "[]" ]]; then
            new_list="['${KB_PATH}']"
        else
            # Remove trailing ] and append new entry
            new_list="${current_list%\]}, '${KB_PATH}']"
        fi
        gsettings set "$KB_SCHEMA" custom-keybindings "$new_list"

        gsettings set "${KB_SUB_SCHEMA}:${KB_PATH}" name    'Neovim IDE'
        gsettings set "${KB_SUB_SCHEMA}:${KB_PATH}" command "${HOME}/.local/bin/nvim-ide"
        gsettings set "${KB_SUB_SCHEMA}:${KB_PATH}" binding "$KB_BINDING"

        info "Registered keybinding: Super+Shift+N → nvim-ide"
    fi
fi

info ""
info "If Super+Shift+N doesn't work immediately, log out and back in (GNOME reloads on login)."
