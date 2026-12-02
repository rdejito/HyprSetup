# Neovim keymaps

Leader is `Space`.

## Global

| Key | Action |
| --- | --- |
| `<leader>w` | Save buffer |
| `<leader>q` | Quit window |
| `<leader>Q` | Quit Neovim |
| `<leader>e` | Toggle netrw file explorer |
| `<leader>/` | Clear search highlight |
| `<leader>h` | Horizontal split |
| `<leader>v` | Vertical split |
| `<leader>x` | Close window |
| `<leader>t` | Open terminal |
| `[b` / `]b` | Previous / next buffer |
| `<C-d>` / `<C-u>` | Half-page down/up, cursor centred |
| `n` / `N` | Search result, cursor centred |
| `<Esc>` in terminal | Return to normal mode |

## Visual mode

| Key | Action |
| --- | --- |
| `J` | Move selection down |
| `K` | Move selection up |

## LSP buffers

These are set only when a language server attaches.

| Key | Action |
| --- | --- |
| `gd` | Goto definition |
| `gD` | Goto declaration |
| `gi` | Goto implementation |
| `gr` | References |
| `K` | Hover |
| `<leader>f` | Format buffer |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code action |
| `[d` / `]d` | Previous / next diagnostic |
| `<C-space>` in insert mode | Trigger completion menu |

Completion also autotriggers on server-defined trigger characters. Use `CTRL-Y`
to accept a completion item.
