local ok, _99 = pcall(require, "99")
if not ok then
	return
end

local cwd = vim.uv.cwd()
local basename = vim.fs.basename(cwd)

_99.setup({
	model = "opencode/big-pickle",
	logger = {
		level = _99.DEBUG,
		path = "/tmp/" .. basename .. ".99.debug",
		print_on_error = true,
	},
	-- Keep tmp_dir inside the project to avoid tool permission issues.
	tmp_dir = "./tmp",
	completion = {
		custom_rules = {
			"scratch/custom_rules/",
		},
		files = {},
		source = "native",
	},
	md_files = {
		"AGENT.md",
	},
})

vim.keymap.set("v", "<leader>9v", function()
	_99.visual()
end, { desc = "99: visual prompt" })

vim.keymap.set("n", "<leader>9x", function()
	_99.stop_all_requests()
end, { desc = "99: stop all requests" })

vim.keymap.set("n", "<leader>9s", function()
	_99.search()
end, { desc = "99: search" })
