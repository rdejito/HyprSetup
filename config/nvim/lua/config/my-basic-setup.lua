-- Helpers
local function list_marked_netrw_files()
	local marked = vim.fn["netrw#Expose"]("netrwmarkfilelist")
	if type(marked) ~= "table" or vim.tbl_isempty(marked) then
		vim.notify("No netrw marked files", vim.log.levels.INFO)
		return
	end

	vim.notify("Netrw marked files:\n" .. table.concat(marked, "\n"), vim.log.levels.INFO)
end

-- Clipboard
vim.keymap.set("v", "<leader>y", '"+y', { desc = "Yank selection to system clipboard", silent = true })

-- File/navigation
vim.keymap.set("n", "<leader>f", "<cmd>Ex<CR>", { desc = "Open netrw", silent = true })
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Telescope find files", silent = true })
vim.keymap.set("n", "<leader>ml", list_marked_netrw_files, { desc = "List netrw marked files", silent = true })
vim.keymap.set("n", "<leader>b", "<cmd>Telescope buffers<CR>", { desc = "Telescope buffers", silent = true })
vim.keymap.set("n", "<leader>lg", "<cmd>Telescope live_grep<CR>", { desc = "Telescope live grep", silent = true })
vim.keymap.set("n", "<leader>?", "<cmd>Telescope keymaps<CR>", { desc = "Telescope keymaps", silent = true })

-- Quickfix
vim.keymap.set("n", "<M-j>", "<cmd>cnext<CR>", { desc = "Next quickfix item", silent = true })
vim.keymap.set("n", "<M-k>", "<cmd>cprev<CR>", { desc = "Previous quickfix item", silent = true })

-- Mason (LSP/DAP/tools installer)
vim.keymap.set("n", "<leader>nm", "<cmd>Mason<CR>", { desc = "Mason: install packages", silent = true })

vim.api.nvim_create_autocmd("FileType", {
	pattern = "mason",
	callback = function()
		vim.wo.winbar = " i:install  u:update  U:update-all  X:uninstall  /:filter  g?:help "
	end,
})

-- Diagnostics
vim.api.nvim_create_user_command("Diagnose", function(opts)
	if opts.fargs[1] == "list" then
		vim.diagnostic.setqflist()
		vim.notify("Diagnostics sent to quickfix list", vim.log.levels.INFO)
		return
	end

	vim.diagnostic.open_float()
end, {
	nargs = "*",
	complete = function()
		return { "list" }
	end,
	desc = "Show diagnostics (float or quickfix list)",
})

vim.api.nvim_create_user_command("MarkedFiles", list_marked_netrw_files, {
	desc = "List netrw marked files",
})

-- Harpoon
local ok_harpoon, harpoon = pcall(require, "harpoon")
if ok_harpoon then
	harpoon:setup()

	vim.keymap.set("n", "<M-a>", function()
		harpoon:list():add()
		vim.notify("Harpoon: added file", vim.log.levels.INFO)
	end, { desc = "Harpoon add file", silent = true })

	vim.keymap.set("n", "<M-q>", function()
		harpoon.ui:toggle_quick_menu(harpoon:list())
	end, { desc = "Harpoon quick menu", silent = true })

	for i = 1, 4 do
		vim.keymap.set("n", "<leader>" .. i, function()
			harpoon:list():select(i)
		end, { desc = "Harpoon select " .. i, silent = true })
	end

	vim.keymap.set("n", "<M-Left>", function()
		harpoon:list():prev()
	end, { desc = "Harpoon previous file", silent = true })

	vim.keymap.set("n", "<M-Right>", function()
		harpoon:list():next()
	end, { desc = "Harpoon next file", silent = true })
end

-- Tabs
for i = 1, 9 do
	vim.keymap.set("n", string.format("<M-%d>", i), function()
		vim.cmd.normal({ args = { i .. "gt" }, bang = true })
	end, { desc = string.format("Go to tab %d", i), silent = true })
end
