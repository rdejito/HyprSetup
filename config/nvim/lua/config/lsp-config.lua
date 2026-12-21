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

-- Java (nvim-jdtls): start per project root. Do not use vim.lsp.enable("jdtls")
-- globally because jdtls needs a workspace/data directory per project.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "java",
	group = vim.api.nvim_create_augroup("user_jdtls_start", { clear = true }),
	callback = function()
		local ok, jdtls = pcall(require, "jdtls")
		if not ok then
			return
		end

		-- Fall back to the file's directory for single-file projects (no build markers).
		local root = vim.fs.root(0, { "gradlew", "mvnw", "pom.xml", "build.gradle", "settings.gradle", ".git" })
			or vim.fs.dirname(vim.api.nvim_buf_get_name(0))

		local workspace = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. vim.fn.fnamemodify(root, ":p:h:t")
		-- Prefer a `jdtls` on PATH (Mason/system); fall back to the manual
		-- install in stdpath("data")/jdtls (Mason's pinned snapshot 404s).
		local jdtls_bin = vim.fn.exepath("jdtls")
		if jdtls_bin == "" then
			jdtls_bin = vim.fn.stdpath("data") .. "/jdtls/bin/jdtls"
		end
		jdtls.start_or_attach({
			cmd = { jdtls_bin, "-data", workspace },
			root_dir = root,
		})
	end,
})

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
		map("n", "[d", function()
			vim.diagnostic.jump({ count = -1 })
		end, "LSP: Previous diagnostic")
		map("n", "]d", function()
			vim.diagnostic.jump({ count = 1 })
		end, "LSP: Next diagnostic")
		map("n", "<leader>lf", function()
			vim.lsp.buf.format({ async = true })
		end, "LSP: Format buffer")
	end,
})
