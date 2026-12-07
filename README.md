# sixcs

Neovim configuration (`>= 0.12`, tested on `0.13`) using `lazy.nvim`, `gruvbox.nvim`, `mason.nvim`, `blink.cmp`, `conform.nvim`, `nvim-treesitter`, `fzf-lua`, and `mini.*` (`mini.files`, `mini.statusline`, `mini.tabline`, `mini.bufremove`).

## Install on a New Machine

### Prerequisites

- Neovim `>= 0.12` (tested on `0.13`)
- `git`, `curl`, `tar`
- `fzf`, `ripgrep` (`rg`), and `fd` (`fd-find` on Ubuntu/WSL) for `fzf-lua`
- A C compiler (`gcc` or `cc`, used by `nvim-treesitter` to compile parsers)
- `python3` (with `venv`/`pip`, used by Mason to install `ty`)

### Setup

Clone into `~/.config/sixcs`:

```bash
git clone https://github.com/qapquiz/sixcs.git ~/.config/sixcs
NVIM_APPNAME=sixcs nvim
```

On first launch:
- `lazy.nvim` bootstraps itself and installs all plugins (including prebuilt `blink.cmp` binaries).
- `mason-lspconfig.nvim` automatically installs `ty`, `ruff`, and `lua_ls` for Python/Lua LSP and `conform.nvim` formatting (`<leader>fm`).
- `mason-tool-installer.nvim` installs `stylua` (and `tree-sitter-cli` if `tree-sitter` is not already in `PATH`).
- `nvim-treesitter` (`main` branch) installs configured language parsers.
