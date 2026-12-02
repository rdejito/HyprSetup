-- HyprSetup Neovim configuration.
-- Minimal native setup: no plugin manager, no third-party plugins.

require("core.options")
require("core.keymaps")
require("core.autocmds")
require("lsp")

vim.cmd.colorscheme("catppuccin-mocha")
