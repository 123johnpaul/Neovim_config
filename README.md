# Neovim IDE — LazyVim on Arch Linux

VS Code-style Neovim with LSP, DAP, Git, fuzzy finding, file tree, tabs, integrated terminal, and Claude Code.

## Install (fresh machine)

```bash
git clone git@github.com:<you>/Neovim_config.git ~/Neovim_config
cd ~/Neovim_config
./install.sh
```

One-time manual steps after install:
1. Run `claude` and log in via the browser.
2. Set terminal font to **JetBrainsMono Nerd Font** in kgx → Preferences → Text.
3. Log out and back in if Super+Shift+N keybinding doesn't fire immediately.

## Options

```
./install.sh --yes              # no prompts (reruns)
./install.sh --dry-run          # print what would happen
./install.sh --only bootstrap   # re-run one step
./install.sh --skip gnome       # skip one step
```

## Update plugins

Inside Neovim: `:Lazy update`
Then commit the updated `nvim/lazy-lock.json` for reproducibility.

## Move into your git repo (after first install)

```bash
git clone git@github.com:<you>/Neovim_config.git ~/Neovim_config_repo
cp -a ~/Neovim_config/. ~/Neovim_config_repo/
cd ~/Neovim_config_repo
./install.sh --only nvim-config   # re-points ~/.config/nvim to the new location
git add -A && git commit -m "Neovim IDE setup" && git push
```

---

## Keymap cheat sheet

### Navigation

| Action | Key |
|---|---|
| Find files | `<C-p>` or `<leader><space>` |
| Grep in project | `<C-S-f>` or `<leader>/` |
| Command palette | `<C-S-p>` or `<leader>sk` |
| Toggle file tree | `<C-b>` or `<leader>e` |
| Switch project | `<leader>fp` |
| Next / previous tab | `<S-l>` / `<S-h>` |
| Recent files | `<leader>fr` |

### Editing

| Action | Key |
|---|---|
| Save | `<C-s>` |
| Format file | `<leader>cf` |
| Rename symbol | `<leader>cr` |
| Code action | `<leader>ca` |
| Go to definition | `gd` |
| Go to references | `gr` |
| Hover docs | `K` |
| Which-key popup | hold `<leader>` |

### Git

| Action | Key |
|---|---|
| LazyGit | `<leader>gg` |
| Open diff view | `<leader>gd` |
| File history (diffview) | `<leader>gh` |
| Close diff view | `<leader>gD` |
| Stage hunk | `<leader>ghs` |
| Blame line | `<leader>ghb` |

### Terminal

| Action | Key |
|---|---|
| Toggle terminal | `<C-/>` or `` <C-`> `` |

### Debugger

| Action | Key |
|---|---|
| Toggle breakpoint | `<leader>db` |
| Start / continue | `<leader>dc` |
| Step over | `<leader>dO` |
| Step into | `<leader>di` |
| Stop | `<leader>dq` |
| DAP UI | `<leader>du` |

### Claude Code

| Action | Key |
|---|---|
| Toggle Claude | `<leader>ac` |
| Focus Claude panel | `<leader>af` |
| Resume session | `<leader>ar` |
| Continue | `<leader>aC` |
| Select model | `<leader>am` |
| Add current buffer | `<leader>ab` |
| Send selection / add file | `<leader>as` (normal or visual) |
| Accept diff | `<leader>aa` |
| Deny diff | `<leader>ad` |

---

## ASSUMPTIONS

Items marked `# ASSUMPTION:` in config files:

1. **`claude.lua`**: claudecode.nvim command names (`ClaudeCode`, `ClaudeCodeFocus`, etc.) match the coder/claudecode.nvim README as of December 2026. Use `:ClaudeCode<Tab>` to discover actual names if any differ.
2. **`claude.lua`**: The `ai.claudecode` LazyVim extra exists in LazyVim v15+. If not, `claude.lua` provides the full plugin spec.
3. **`lsp.lua`**: `rust-analyzer` is on PATH via `rustup component add rust-analyzer`. Mason installs its own copy as fallback.
4. **`lazyvim.json`**: Extra names are correct for LazyVim v15. The bootstrap script verifies and removes any that don't exist in the installed version.
5. **`keymaps.lua`**: `<C-S-f>` and `<C-S-p>` require kgx to forward Ctrl+Shift combos. Skip those bindings if the keys don't arrive.
6. **`50-gnome.sh`**: Super+Shift+N is the GNOME keybinding — verified free before setting.
