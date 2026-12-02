-- Native LSP setup. No lspconfig, no Mason, no completion plugin.

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true
capabilities.textDocument.completion.completionItem.resolveSupport = {
  properties = { "documentation", "detail", "additionalTextEdits" },
}

vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

local function on_attach(client, bufnr)
  vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

  if client.server_capabilities.completionProvider then
    vim.lsp.completion.enable(true, client.id, bufnr, {
      autotrigger = true,
      convert = function(item)
        return { abbr = item.label:gsub("%b()", "") }
      end,
    })
  end

  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  map("n", "gd", vim.lsp.buf.definition, "Goto definition")
  map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
  map("n", "gi", vim.lsp.buf.implementation, "Goto implementation")
  map("n", "gr", vim.lsp.buf.references, "References")
  map("n", "K", vim.lsp.buf.hover, "Hover")
  map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map("n", "[d", vim.diagnostic.goto_prev, "Previous diagnostic")
  map("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("HyprSetupLspAttach", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client then
      on_attach(client, args.buf)
    end
  end,
})

local servers = {
  lua = {
    name = "lua-language-server",
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { ".git", ".luarc.json", "lua" },
    settings = {
      Lua = {
        diagnostics = { globals = { "vim" } },
        workspace = { checkThirdParty = false },
        telemetry = { enable = false },
      },
    },
  },
  sh = {
    name = "bash-language-server",
    cmd = { "bash-language-server", "start" },
    filetypes = { "sh", "bash" },
    root_markers = { ".git" },
  },
  json = {
    name = "vscode-json-languageserver",
    cmd = { "vscode-json-languageserver", "--stdio" },
    filetypes = { "json", "jsonc" },
    root_markers = { ".git" },
  },
  yaml = {
    name = "yaml-language-server",
    cmd = { "yaml-language-server", "--stdio" },
    filetypes = { "yaml", "yml" },
    root_markers = { ".git" },
  },
  markdown = {
    name = "marksman",
    cmd = { "marksman", "server" },
    filetypes = { "markdown" },
    root_markers = { ".git" },
  },
  sql = {
    name = "sqls",
    cmd = { "sqls" },
    filetypes = { "sql" },
    root_markers = { ".git" },
  },
}

local filetype_server = {
  lua = "lua",
  sh = "sh",
  bash = "sh",
  json = "json",
  jsonc = "json",
  yaml = "yaml",
  yml = "yaml",
  markdown = "markdown",
  sql = "sql",
}

local warned = {}

local function start_for_buffer(bufnr)
  local ft = vim.bo[bufnr].filetype
  local key = filetype_server[ft]
  if not key then
    return
  end

  local spec = servers[key]
  local exe = spec.cmd[1]
  if vim.fn.executable(exe) ~= 1 then
    if not warned[exe] then
      warned[exe] = true
      vim.notify(
        ("LSP server '%s' not found; %s support is disabled until it is installed"):format(exe, key),
        vim.log.levels.WARN
      )
    end
    return
  end

  local name = vim.api.nvim_buf_get_name(bufnr)
  local fallback = name ~= "" and vim.fn.fnamemodify(name, ":p:h") or vim.fn.getcwd()
  local root = vim.fs.root(bufnr, spec.root_markers) or fallback

  vim.lsp.start({
    name = spec.name,
    cmd = spec.cmd,
    filetypes = spec.filetypes,
    root_dir = root,
    capabilities = capabilities,
    settings = spec.settings,
  }, { bufnr = bufnr })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("HyprSetupLspStart", { clear = true }),
  callback = function(args)
    start_for_buffer(args.buf)
  end,
})

-- Catch buffers opened before this module was loaded (for example `nvim file.lua`).
for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(bufnr) then
    start_for_buffer(bufnr)
  end
end
