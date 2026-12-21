return {
	"iamcco/markdown-preview.nvim",
	cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
	ft = { "markdown" },
	-- Downloads the prebuilt server binary into app/bin/.
	-- Sync variant: the async mkdp#util#install() opens a terminal split
	-- that is easy to interrupt, leaving the plugin with no server binary.
	build = function()
		vim.fn["mkdp#util#install_sync"]()
	end,
	-- `init` runs before the plugin loads; plugin/mkdp.vim snapshots these
	-- globals when it is sourced, so setting them in `config` is too late.
	init = function()
		vim.g.mkdp_auto_start = 0 -- manual via <leader>mp, not on every BufEnter
		vim.g.mkdp_auto_close = 1
		vim.g.mkdp_browser = "" -- "" = xdg-open (default browser)
		vim.g.mkdp_echo_preview_url = 1
		vim.g.mkdp_filetypes = { "markdown" }
		vim.g.mkdp_theme = "dark"
		vim.g.mkdp_preview_options = {
			disable_sync_scroll = 0,
			sync_scroll_type = "middle",
			hide_yaml_meta = 1,
			content_editable = false,
		}
	end,
	keys = {
		{
			"<leader>mp",
			"<cmd>MarkdownPreviewToggle<CR>",
			ft = "markdown",
			desc = "Markdown preview toggle",
		},
	},
}
