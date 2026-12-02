-- Hand-written Catppuccin Mocha colorscheme matching the Kitty/SDDM palette.
-- No plugin required.

vim.g.colors_name = "catppuccin-mocha"

if vim.g.syntax_on == 1 then
  vim.cmd("syntax reset")
end

vim.opt.termguicolors = true
vim.opt.background = "dark"

local c = {
  rosewater = "#f5e0dc",
  flamingo = "#f2cdcd",
  pink = "#f5c2e7",
  mauve = "#cba6f7",
  red = "#f38ba8",
  maroon = "#eba0ac",
  peach = "#fab387",
  yellow = "#f9e2af",
  green = "#a6e3a1",
  teal = "#94e2d5",
  sky = "#89dceb",
  sapphire = "#74c7ec",
  blue = "#89b4fa",
  lavender = "#b4befe",
  text = "#cdd6f4",
  subtext1 = "#bac2de",
  subtext0 = "#a6adc8",
  overlay2 = "#cacede",
  overlay1 = "#a6adc8",
  overlay0 = "#6c7086",
  surface2 = "#585b70",
  surface1 = "#45475a",
  surface0 = "#313244",
  base = "#1e1e2e",
  mantle = "#181825",
  crust = "#11111b",
}

local function hi(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- Editor.
hi("Normal", { fg = c.text, bg = c.base })
hi("NormalNC", { fg = c.subtext1, bg = c.mantle })
hi("SignColumn", { bg = c.base })
hi("LineNr", { fg = c.overlay0, bg = c.base })
hi("CursorLineNr", { fg = c.yellow, bg = c.surface0, bold = true })
hi("CursorLine", { bg = c.surface0 })
hi("CursorColumn", { bg = c.surface0 })
hi("ColorColumn", { bg = c.surface0 })
hi("Visual", { bg = c.surface2, fg = c.text })
hi("VisualNOS", { bg = c.surface1 })
hi("Search", { fg = c.yellow, bg = c.surface1, bold = true })
hi("IncSearch", { fg = c.base, bg = c.peach, bold = true })
hi("MatchParen", { fg = c.mauve, bg = c.surface1, bold = true })
hi("Substitute", { fg = c.base, bg = c.pink })
hi("Whitespace", { fg = c.surface1 })

-- Statusline, tabline and split borders.
hi("StatusLine", { fg = c.text, bg = c.surface0 })
hi("StatusLineNC", { fg = c.overlay0, bg = c.mantle })
hi("TabLine", { fg = c.subtext0, bg = c.mantle })
hi("TabLineFill", { bg = c.mantle })
hi("TabLineSel", { fg = c.base, bg = c.mauve, bold = true })
hi("WinSeparator", { fg = c.surface1, bg = c.base })
hi("VertSplit", { fg = c.surface1, bg = c.base })

-- Completion and wild menus.
hi("Pmenu", { fg = c.text, bg = c.mantle })
hi("PmenuSel", { fg = c.base, bg = c.mauve, bold = true })
hi("PmenuSbar", { bg = c.surface0 })
hi("PmenuThumb", { bg = c.surface2 })
hi("WildMenu", { fg = c.base, bg = c.yellow, bold = true })

-- Folds and diff.
hi("Folded", { fg = c.overlay0, bg = c.mantle })
hi("FoldColumn", { fg = c.overlay0, bg = c.base })
hi("DiffAdd", { bg = "#1e3b2e" })
hi("DiffChange", { bg = "#3b3320" })
hi("DiffDelete", { fg = c.red, bg = "#3b1e28" })
hi("DiffText", { bg = "#4a4020" })

-- Syntax.
hi("Comment", { fg = c.overlay0, italic = true })
hi("Identifier", { fg = c.text })
hi("Function", { fg = c.blue })
hi("Keyword", { fg = c.mauve })
hi("Statement", { fg = c.mauve })
hi("Conditional", { fg = c.mauve })
hi("Repeat", { fg = c.mauve })
hi("Operator", { fg = c.sky })
hi("String", { fg = c.green })
hi("Character", { fg = c.green })
hi("Constant", { fg = c.peach })
hi("Number", { fg = c.peach })
hi("Boolean", { fg = c.peach })
hi("Float", { fg = c.peach })
hi("Type", { fg = c.yellow })
hi("Structure", { fg = c.yellow })
hi("Special", { fg = c.sky })
hi("PreProc", { fg = c.pink })
hi("Include", { fg = c.pink })
hi("Define", { fg = c.pink })
hi("Macro", { fg = c.pink })
hi("Tag", { fg = c.mauve })
hi("Underlined", { underline = true })
hi("Error", { fg = c.red })
hi("Todo", { fg = c.yellow, bg = c.surface0, bold = true })
hi("Ignore", { fg = c.surface1 })

-- LSP references and diagnostics.
hi("LspReferenceText", { bg = c.surface1 })
hi("LspReferenceRead", { bg = c.surface1 })
hi("LspReferenceWrite", { bg = c.surface2 })
hi("LspInlayHint", { fg = c.overlay0 })

hi("DiagnosticError", { fg = c.red })
hi("DiagnosticWarn", { fg = c.yellow })
hi("DiagnosticInfo", { fg = c.blue })
hi("DiagnosticHint", { fg = c.teal })
hi("DiagnosticOk", { fg = c.green })

hi("DiagnosticVirtualTextError", { link = "DiagnosticError" })
hi("DiagnosticVirtualTextWarn", { link = "DiagnosticWarn" })
hi("DiagnosticVirtualTextInfo", { link = "DiagnosticInfo" })
hi("DiagnosticVirtualTextHint", { link = "DiagnosticHint" })

hi("DiagnosticSignError", { link = "DiagnosticError" })
hi("DiagnosticSignWarn", { link = "DiagnosticWarn" })
hi("DiagnosticSignInfo", { link = "DiagnosticInfo" })
hi("DiagnosticSignHint", { link = "DiagnosticHint" })

hi("DiagnosticUnderlineError", { undercurl = true, sp = c.red })
hi("DiagnosticUnderlineWarn", { undercurl = true, sp = c.yellow })
hi("DiagnosticUnderlineInfo", { undercurl = true, sp = c.blue })
hi("DiagnosticUnderlineHint", { undercurl = true, sp = c.teal })

-- netrw.
hi("netrwDir", { fg = c.blue })
hi("netrwSymlink", { fg = c.sky })
hi("netrwExe", { fg = c.green })
hi("netrwClassify", { fg = c.overlay0 })
hi("netrwComment", { fg = c.overlay0, italic = true })
hi("netrwHide", { fg = c.pink })
hi("netrwList", { fg = c.mauve })
hi("netrwHelpCmd", { fg = c.teal })
hi("netrwVersion", { fg = c.overlay0 })
