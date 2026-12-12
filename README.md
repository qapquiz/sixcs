# sixcs

Neovim configuration (`>= 0.12`, tested on `0.13`) using `lazy.nvim`, `gruvbox.nvim`, `mason.nvim`, `blink.cmp`, `conform.nvim`, `nvim-treesitter`, `fzf-lua`, and `mini.*` (`mini.files`, `mini.statusline`, `mini.tabline`, `mini.bufremove`, `mini.comment`).

## Install on a New Machine

### Prerequisites

- Neovim `>= 0.12` (tested on `0.13`)
- `git`, `curl`, `tar`
- `fzf`, `bgrep` or `ripgrep` (`rg`), and `bfd` or `fd` (`fd-find` on Ubuntu/WSL) for `fzf-lua`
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
- `nvim-treesitter` (`main` branch) installs configured language parsers (requires `tree-sitter` in `PATH` or installed via `:Mason`).

Install LSP servers and formatters manually with `:MasonInstallAll` (or individually via `:Mason`): installs `ty`, `ruff`, `lua-language-server`, `stylua`, and `tree-sitter-cli` (only if `tree-sitter` is not in `PATH`). Installed LSP servers are enabled automatically by `mason-lspconfig.nvim`.
