-- Lua LSP
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				checkThirdParty = false,
			},
			telemetry = { enable = false },
		},
	},
})

vim.lsp.enable("lua_ls")

-- Java (nvim-jdtls is installed; keep lspconfig entry enabled for basic setups)
vim.lsp.enable("jdtls")

-- Diagnostics UI
vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { border = "rounded" },
})

-- LSP keymaps (buffer-local when an LSP attaches)
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
	callback = function(event)
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc, silent = true })
		end

		map("n", "gd", vim.lsp.buf.definition, "LSP: Go to definition")
		map("n", "gr", vim.lsp.buf.references, "LSP: References")
		map("n", "gI", vim.lsp.buf.implementation, "LSP: Go to implementation")
		map("n", "gy", vim.lsp.buf.type_definition, "LSP: Type definition")
		map("n", "K", vim.lsp.buf.hover, "LSP: Hover")
		map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
		map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code action")
		map("n", "<leader>ds", vim.diagnostic.open_float, "LSP: Line diagnostics")
		map("n", "[d", vim.diagnostic.goto_prev, "LSP: Previous diagnostic")
		map("n", "]d", vim.diagnostic.goto_next, "LSP: Next diagnostic")
		map("n", "<leader>lf", function()
			vim.lsp.buf.format({ async = true })
		end, "LSP: Format buffer")
	end,
})
