-- Autocommands: yank feedback, cursor restore, whitespace, filetype tweaks.

local group = vim.api.nvim_create_augroup("HyprSetupNeovim", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local last = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= last then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

local trim_skip = {
  markdown = true,
  text = true,
  gitcommit = true,
  diff = true,
  help = true,
  netrw = true,
}

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function()
    if trim_skip[vim.bo.filetype] then
      return
    end
    vim.cmd([[keepjumps keeppatterns %s/\s\+$//e]])
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
  end,
})
