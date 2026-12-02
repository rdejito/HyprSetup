-- Leader and global keymaps. LSP-local keymaps live in lua/lsp.lua.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set

-- Buffers and files.
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save buffer" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qall<CR>", { desc = "Quit Neovim" })
map("n", "<leader>e", "<cmd>Lex<CR>", { desc = "Toggle file explorer" })
map("n", "<leader>/", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "[b", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "]b", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- Splits and terminal.
map("n", "<leader>h", "<cmd>split<CR>", { desc = "Horizontal split" })
map("n", "<leader>v", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>x", "<cmd>close<CR>", { desc = "Close window" })
map("n", "<leader>t", "<cmd>terminal<CR>", { desc = "Open terminal" })
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

-- Navigation that keeps the cursor centred.
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down, centred" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up, centred" })
map("n", "n", "nzzzv", { desc = "Next search result, centred" })
map("n", "N", "Nzzzv", { desc = "Previous search result, centred" })

-- Visual-mode block movement.
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Native LSP completion: autotrigger handles most cases, this forces the menu.
map("i", "<C-space>", "<cmd>lua vim.lsp.completion.get()<CR>", { desc = "Trigger LSP completion" })
