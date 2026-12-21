local languages = {
	"python",
	"css",
	"html",
	"javascript",
	"typescript",
	"tsx",
	"json",
	"java",
	"rust",
	"markdown",
	"markdown_inline",
	"lua",
}

-- Filetypes that differ from their tree-sitter language name
-- (javascriptreact -> javascript, typescriptreact -> tsx).
local filetypes = vim.list_extend(vim.deepcopy(languages), {
	"javascriptreact",
	"typescriptreact",
	"jsonc",
})

return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ok, ts = pcall(require, "nvim-treesitter")
		if not ok then
			return
		end

		ts.setup({})

		if vim.fn.executable("tree-sitter") == 1 then
			pcall(ts.install, languages)
		else
			vim.schedule(function()
				vim.notify(
					"nvim-treesitter: `tree-sitter` CLI not found; parser install skipped. Install tree-sitter-cli to enable automatic parser installs.",
					vim.log.levels.WARN
				)
			end)
		end

		local group = vim.api.nvim_create_augroup("user_treesitter_start", { clear = true })
		vim.api.nvim_create_autocmd("FileType", {
			group = group,
			pattern = filetypes,
			callback = function(args)
				pcall(vim.treesitter.start, args.buf)
			end,
		})
	end,
}
