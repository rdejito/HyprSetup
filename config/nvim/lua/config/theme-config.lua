local catppuccin = require("catppuccin")
local lualine = require("lualine")
local bufferline = require("bufferline")
local startup = require("startup")
local dashboard = require("startup.themes.dashboard")

local version = vim.version()
local nvim_version = string.format("%d.%d.%d", version.major, version.minor, version.patch)

-- Catppuccin
catppuccin.setup({
	flavour = "mocha",
	show_end_of_buffer = true,
	transparent_background = true,
	color_overrides = {
		mocha = {
			base = "#1a1325",
			mantle = "#140e1d",
			crust = "#100a17",
			surface0 = "#2a2038",
			surface1 = "#352a45",
			surface2 = "#413452",
		},
	},
	custom_highlights = function(colors)
		return {
			CursorLineNr = { fg = colors.mauve, bold = true },
			LineNr = { fg = "#7a6b8f" },
			Visual = { bg = "#3a2c4f" },
			IncSearch = { bg = colors.mauve, fg = colors.base },
			Search = { bg = "#5b3f7a", fg = colors.text },
			FloatBorder = { fg = colors.mauve, bg = colors.none },
			WinSeparator = { fg = "#5a4a72" },
		}
	end,
})

-- Lualine
local lualine_theme = "auto"
local ok_lualine_theme, catppuccin_lualine = pcall(require, "lualine.themes.catppuccin")
if ok_lualine_theme then
	lualine_theme = catppuccin_lualine
end

lualine.setup({
	options = {
		icons_enabled = true,
		theme = lualine_theme,
		component_separators = { left = "", right = "" },
		section_separators = { left = "", right = "" },
		disabled_filetypes = {
			statusline = {},
			winbar = {},
		},
		always_divide_middle = true,
		globalstatus = false,
		refresh = {
			statusline = 1000,
			tabline = 1000,
			winbar = 1000,
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch", "diff", "diagnostics" },
		lualine_c = { { "filename", path = 1 } },
		lualine_x = {},
		lualine_y = {},
		lualine_z = {},
	},
	inactive_sections = {
		lualine_a = {},
		lualine_b = {},
		lualine_c = { { "filename", color = { fg = "#999999" } } },
		lualine_x = { "location" },
		lualine_y = {},
		lualine_z = {},
	},
	tabline = {},
	winbar = {},
	inactive_winbar = {},
	extensions = {},
})

-- Bufferline (tabs)
vim.opt.termguicolors = true

local selected_fg = "#f5eefe"
local selected_bg = "#3a274f"
local indicator_fg = "#cba6f7"

bufferline.setup({
	options = {
		mode = "tabs",
		numbers = "ordinal",
		indicator = { icon = "█ " },
	},
	highlights = {
		fill = { bg = "#1a1126" },
		buffer_selected = { fg = selected_fg, bg = selected_bg, bold = true },
		numbers_selected = { fg = indicator_fg, bg = selected_bg, bold = true },
		close_button_selected = { fg = selected_fg, bg = selected_bg },
		modified_selected = { fg = "#d8b4fe", bg = selected_bg },
		indicator_selected = { fg = indicator_fg, bg = selected_bg },
		tab_separator = { fg = "#1a1126", bg = selected_bg },
	},
})

-- Startup dashboard
local art = {
	"Ret'su Startto!",
	"",

	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡾⠉⠀⠀⠉⠳⣄⣀⣀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⣤⠶⠷⣤⡞⠉⠙⠚⠋⠉⠉⠉⠙⠓⠶⣤⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⡴⠛⠉⠀⠉⢑⠀⠀⠀⠀⠦⢤⣀⠀⠉⠒⠤⣀⠀⠙⢷⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠞⠉⠀⠀⠀⢀⠔⠋⠀⠀⠀⠀⠀⠀⠈⠻⣆⠀⠀⠈⠃⠀⠀⢙⣷⣤⡀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⡴⠋⠀⠀⠀⠀⡰⠋⠀⠀⠀⠀⠀⠀⢀⠀⠀⠀⠙⡆⠀⣴⠋⠉⠉⣻⣧⣈⡻⣦⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⠞⠁⢀⠀⠀⠀⠀⣰⠁⠀⠀⠀⠀⠀⠀⠀⠀⢆⠀⠀⠀⠹⡀⢸⡄⠀⣠⣿⠉⠛⢷⣿⠇⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡼⠁⣠⣶⠏⠀⠀⢠⣿⡏⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⡄⠀⠀⠀⢇⠀⠛⠛⣻⡇⠀⠀⠀⠙⢷⣄⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⣼⢃⡞⢁⡟⠀⠀⠀⣿⠃⣧⠀⠀⠀⠀⠀⠀⣴⡄⠀⠀⢣⠀⠀⠀⢸⠀⠀⡴⢻⠃⠀⠀⠀⠀⠀⠙⠷⣤⣄⣠",
	"⠀⢀⠀⠀⠈⢷⠀⠀⠀⣿⣸⠀⣸⠁⠀⠀⢰⠇⠘⠹⣦⠀⣷⣄⠀⠀⡟⠙⢦⣄⣸⠀⠀⠀⢸⡖⠋⢀⢿⠀⠀⢆⠀⠀⠀⠀⠀⠀⣀⣴",
	"⠀⠈⠳⠄⠀⠀⠀⠀⠀⠘⣿⡿⠋⠀⡸⠀⢸⣠⣤⣤⡈⠛⠛⠈⠛⠒⢋⣠⣤⣈⢹⠀⠀⠀⢸⣿⡖⢋⣼⠀⠀⠀⠣⡀⠀⠹⣿⠉⠉⠀",
	"⢤⣄⣀⠀⠀⠀⠀⢸⣒⠉⠁⢀⡀⢠⡇⠀⢺⠿⢹⣶⡅⠀⠀⠀⠀⠀⠀⣽⣍⠻⢿⡆⠀⠀⢸⣟⣛⠛⢾⠀⠀⠀⢀⠈⠂⠀⢻⣄⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠉⢹⡇⢻⡇⠀⢸⡇⠸⣿⣿⠀⠀⠀⠀⠀⠀⣿⣿⡆⢈⠇⠀⠀⢸⡏⠁⠁⢸⡄⠀⠀⠈⠆⠀⡀⠀⢻⡄⠀",
	"⠀⠒⠛⠁⠀⠀⠀⠀⢀⣤⣤⣘⢷⣄⣇⠀⢸⣧⡀⠰⠇⠀⠀⠄⠀⠀⠀⢉⣉⠁⢸⠀⠀⢀⣿⣀⣀⣠⣾⡇⠀⠀⠀⠀⠀⢿⡀⢸⡇⠀",
	"⠀⠀⠀⠀⠀⠀⠀⢀⡾⠁⠀⠙⠻⣯⡽⠷⢼⣿⣿⣶⡦⠖⠛⢶⣄⣀⣀⠈⣥⣴⣾⣤⣾⣾⣿⣿⠋⢁⣼⣷⠀⢀⡄⠀⣠⣿⣧⠞⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⣼⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠀⠀⠀⠈⣿⡿⠛⠛⠛⢋⠡⠝⢿⣯⣁⡙⠛⠋⠻⠷⠞⠋⠓⠛⠋⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⢠⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⡇⠈⠀⢁⣠⣶⣾⣿⣿⣿⣿⣷⡄⢀⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⢀⡴⠋⠀⠀⠀⣶⣶⠄⠀⠀⠀⠀⣤⣶⡄⠀⠀⠀⠀⠀⢷⡀⣴⣿⣿⣿⣿⠟⠛⠉⠉⠻⣷⣿⣿⣧⠀⠀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠚⢉⣿⣟⣀⠀⠀⠀⠉⠉⠀⠐⠒⠤⠀⠙⠛⣉⠄⠀⠀⠤⠤⢤⡿⠛⠉⣀⣀⣀⡈⠓⢦⡀⠀⠸⣿⣿⢿⣿⣶⣦⡀⠀⠀⠀⠀⠀",
	"⠀⠀⢠⠯⠾⠻⣧⠔⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣛⠲⣤⣼⣁⡀⠛⠉⠀⢈⣿⠀⠀⢳⠀⠀⢿⣿⣿⣿⣿⣿⣿⣿⣶⣤⠀⠀",
	"⠀⠀⣿⠀⠀⠀⢸⠟⣶⠀⠀⠀⢀⠀⠀⠀⠀⣀⠀⠀⠀⡠⠞⠋⠁⠀⠀⠉⠛⠛⠛⡋⠀⠀⠀⠈⡇⠀⢸⣿⣿⣿⣿⣿⣿⢻⣿⡏⠀⠀",
	"⠀⠀⢿⡄⠀⠀⢸⡄⣿⡀⠀⠀⢸⡦⢤⡀⠀⡇⠀⠀⡼⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠠⠀⠀⠀⠀⠁⠀⢸⣿⣿⣿⣿⣿⡿⣿⣟⡀⠀⠀",
	"⠀⠀⠈⢿⣄⣀⣠⣴⠛⠷⣤⣤⡿⠀⠀⠈⠑⣿⢦⣴⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠀⠀⠀⠀⠘⠀⠘⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠆",
	"⠀⠀⠀⠀⠉⢿⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣷⠐⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⡀⠀⣿⣿⣿⣼⣿⣷⣾⣿⣿⠟⠀",
	"⠀⠀⠀⠀⠀⠀⣧⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⢷⣌⣁⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣭⣀⠀⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀",
	"⠀⠀⠀⠀⠀⢀⣼⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠉⠹⣦⡀⠀⠀⠀⠀⠀⠀⠀⢀⣠⡴⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀",
	"",
	"by kvy :3",
	"",
	"original config by rushhh",
}

local function set_startup_highlights()
	local set = vim.api.nvim_set_hl
	set(0, "StartupHeader", { fg = "#F5C2FF", bold = true })
	set(0, "StartupBody", { fg = "#CBA6F7" })
	set(0, "StartupFooter", { fg = "#DDB6F2" })
	set(0, "StartupCommands", { fg = "#E9D5FF" })
	set(0, "StartupKeys", { fg = "#B4A1FF", bold = true })
end

set_startup_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
	callback = set_startup_highlights,
})

dashboard.header = {
	type = "text",
	align = "center",
	fold_section = false,
	title = "Header",
	margin = 5,
	content = { "Neovim Version: " .. nvim_version },
	highlight = "StartupHeader",
	default_color = "",
	oldfiles_amount = 0,
}

dashboard.body = {
	type = "text",
	align = "center",
	fold_section = false,
	title = "Body",
	margin = 5,
	content = art,
	highlight = "StartupBody",
	default_color = "",
	oldfiles_amount = 0,
}

dashboard.footer = {
	type = "mapping",
	align = "center",
	fold_section = false,
	title = "Basic Commands",
	margin = 5,
	content = {
		{ "  Find File", "Telescope find_files", "<leader>ff" },
		{ "󰍉  Find Word", "Telescope live_grep", "<leader>lg" },
		{ "  Buffers", "Telescope buffers", "<leader>b" },
		{ "  Keymaps", "Telescope keymaps", "<leader>?" },
		{ "  File Explorer", "Ex", "<leader>f" },
	},
	highlight = "StartupCommands",
	default_color = "",
	oldfiles_amount = 0,
}

-- startup.nvim uses different highlight keys in some themes/versions; set both safely.
dashboard.footer.highlight_key = "StartupKeys"

startup.setup(dashboard)
