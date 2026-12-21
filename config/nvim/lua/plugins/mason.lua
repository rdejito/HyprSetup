return {
	{
		"mason-org/mason.nvim",
		opts = {
			ui = {
				icons = {
					package_installed = "✓",
					package_pending = "✓",
					package_uninstalled = "✗",
				},
				keymaps = {
					toggle_package_expand = "<CR>",
					install_package = "i",
					update_package = "u",
					check_package_version = "c",
					update_all_packages = "U",
					check_outdated_packages = "C",
					uninstall_package = "X",
					cancel_installation = "<C-c>",
					apply_language_filter = "<C-f>",
					toggle_help = "g?",
				},
			},
		},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
		},
		opts = {
			-- LSP servers (mason-lspconfig names). Non-LSP tools (stylua, prettier, eslint_d)
			-- are not managed here; install them via :Mason or a tool installer.
			ensure_installed = {
				"lua_ls",
				"html",
				"cssls",
				"ts_ls",
				"jsonls",
				"ruff",
				"clangd",
				"basedpyright",
				"emmet_language_server",
				"markdown_oxide",
				"rust_analyzer",
				-- jdtls intentionally not in ensure_installed: Mason's pinned
				-- snapshot tarball currently 404s upstream. It is installed
				-- manually to stdpath("data")/jdtls (see config/lsp-config.lua)
				-- and started per-project by nvim-jdtls, not auto-enabled.
			},
			-- Auto-enable installed servers via vim.lsp.enable() (nvim 0.11+).
			-- jdtls is handled by nvim-jdtls per-project, not globally.
			automatic_enable = {
				exclude = { "jdtls" },
			},
		},
	},
	{
		"mfussenegger/nvim-jdtls",
	},
}
