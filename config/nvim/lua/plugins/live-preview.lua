return {
	"brianhuster/live-preview.nvim",
	cmd = "LivePreview",
	ft = { "html" },
	config = function()
		require("livepreview.config").set({
			port = 5500,
			address = "127.0.0.1",
			browser = "default", -- vim.ui.open -> xdg-open (default browser)
			-- Serve the current file's directory, so previewing works
			-- for files outside the cwd. Start it from the project's
			-- root HTML file so sibling css/js assets resolve.
			dynamic_root = true,
			sync_scroll = false, -- markdown sync-scroll is iamcco's preview's job
			picker = "telescope",
		})
	end,
	keys = {
		{
			"<leader>hp",
			function()
				if require("livepreview").is_running() then
					vim.cmd("LivePreview close")
				else
					vim.cmd("LivePreview start")
				end
			end,
			ft = "html",
			desc = "HTML preview toggle",
		},
	},
}
