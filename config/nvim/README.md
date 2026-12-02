# Neovim config

Minimal, native Neovim configuration for this HyprSetup desktop.

- No plugin manager.
- No third-party plugins.
- Hand-written Catppuccin Mocha colorscheme matching the Kitty palette.
- Native `vim.lsp` with built-in completion (`vim.lsp.completion`).
- Native netrw, `:terminal`, and `:vimgrep` instead of plugin equivalents.

`~/.config/nvim` is a symlink to this directory. `install.sh` recreates it
automatically because it links every `config/*` entry into `~/.config`.

## Layout

```text
init.lua                       entry point
colors/catppuccin-mocha.lua    local colorscheme
lua/core/options.lua           editor options
lua/core/keymaps.lua           global keymaps
lua/core/autocmds.lua          yank, cursor, whitespace, filetype tweaks
lua/lsp.lua                    native LSP servers, completion, diagnostics
../../docs/nvim-keymaps.md     keymap cheatsheet
```

## Language servers

The config starts servers only when its executable is found. Missing servers
produce a one-time warning and are skipped.

Official repository servers:

```bash
sudo pacman -S --needed \
  lua-language-server \
  bash-language-server \
  yaml-language-server \
  vscode-json-languageserver \
  marksman
```

SQL is AUR-only and currently flagged out-of-date. This setup uses `aur/sqls`:

```bash
paru -S --needed sqls
```

Alternatives are `aur/sqls-bin`, `aur/go-sqls-git`, or building locally with
`cargo install sqls --locked`.

`sqls` attaches without a database connection. For SQL completions, add
`~/.config/sqls/config.yml` with a MariaDB connection once credentials and
access scope are defined.

## Verification

```bash
nvim --headless -c 'lua print(vim.g.colors_name)' -c 'qa!'
nvim --headless -c 'checkhealth vim.lsp' -c 'qa!'
```

Open a `.lua`, `.sh`, `.json`, `.yaml`, `.md`, or `.sql` file and run `:LspInfo`
equivalent with:

```vim
:lua print(vim.inspect(vim.lsp.get_clients({ bufnr = 0 })))
```
