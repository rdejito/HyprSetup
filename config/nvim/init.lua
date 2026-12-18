-- Leaders (must be set before lazy.nvim loads plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Plugin manager (bootstraps lazy.nvim and loads plugin specs)
require("config.lazy")

-- Core configuration modules
require("config.my-basic-setup")
require("config.lsp-config")
require("config.theme-config")
require("config.ai_implementation")

-- Options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.wrap = false
vim.opt.scrolloff = 6
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.termguicolors = true
vim.opt.guicursor = "i:block"

vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.opt.swapfile = false
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = false
vim.opt.smartindent = true

-- Colorscheme
vim.cmd.colorscheme("catppuccin")

-- Clear search highlight with Esc
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight", silent = true })

-- Plugin setup: hbac (auto-close unused buffers)
local ok_hbac, hbac = pcall(require, "hbac")
if ok_hbac then
	hbac.setup({
		autoclose = true, -- set to false to close manually
		threshold = 20, -- start closing unedited buffers once this many are open
		close_command = function(bufnr)
			vim.api.nvim_buf_delete(bufnr, {})
		end,
		close_buffers_with_windows = false,
	})
end

-- Neovide
local function setup_neovide()
	vim.g.neovide_fullscreen = true
	vim.g.neovide_cursor_animation_length = 0.25
	vim.g.neovide_cursor_smooth_blink = true
	vim.g.neovide_opacity = 0.80
	vim.g.neovide_window_blurred = true
	vim.g.neovide_cursor_vfx_mode = "wireframe"

	if vim.g.neovide_scale_factor == nil then
		vim.g.neovide_scale_factor = 1.0
	end

	local function change_scale_factor(delta)
		local current = vim.g.neovide_scale_factor or 1.0
		local new_scale = math.max(0.1, current + delta)
		vim.g.neovide_scale_factor = new_scale
	end

	vim.keymap.set({ "n", "v" }, "<C-=>", function() change_scale_factor(0.1) end, { desc = "Increase Neovide scale" })
	vim.keymap.set({ "n", "v" }, "<C-->", function() change_scale_factor(-0.1) end, { desc = "Decrease Neovide scale" })
	vim.keymap.set({ "n", "v" }, "<C-0>", function() vim.g.neovide_scale_factor = 1.0 end, { desc = "Reset Neovide scale" })
	vim.keymap.set({ "n", "v" }, "<C-V>", '"+P', { desc = "Paste from system clipboard" })

	vim.api.nvim_set_hl(0, "Cursor", { bg = "#faf200", fg = "black" })
	vim.api.nvim_set_hl(0, "lCursor", { bg = "#faf200", fg = "black" })
	vim.opt.guicursor = "n-v-c:block-Cursor,i-ci-ve:ver25-Cursor"

	vim.api.nvim_set_hl(0, "Normal", { bg = "#000000" })
	vim.api.nvim_set_hl(0, "StatusLine", { bg = "#0a0a12" })
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "#131324" })
end

if vim.g.neovide then
	setup_neovide()
end

vim.api.nvim_create_autocmd("UIEnter", {
	callback = function()
		if vim.g.neovide then
			setup_neovide()
		end
	end,
})

-- Discord presence (cord.nvim) - optional plugin
local ok_cord, cord = pcall(require, "cord")
if ok_cord then
	cord.setup({})
end

-- Netrw
vim.api.nvim_create_autocmd("FileType", {
	pattern = "netrw",
	callback = function()
		vim.cmd("hi! link netrwMarkFile Search")
	end,
})
