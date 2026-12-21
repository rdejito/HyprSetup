return {
	"axkirillov/hbac.nvim",
	opts = {
		autoclose = true, -- set to false to close manually
		threshold = 20, -- start closing unedited buffers once this many are open
		close_command = function(bufnr)
			vim.api.nvim_buf_delete(bufnr, {})
		end,
		close_buffers_with_windows = false,
	},
}
