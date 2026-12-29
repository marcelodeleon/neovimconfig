local function get_poetry_venv()
  if vim.fn.executable("poetry") == 0 then
    return nil
  end

  local result = vim.system({ "poetry", "env", "info", "--path" }, {
    cwd = vim.fn.getcwd(),
    text = true,
  }):wait()

  if result.code == 0 then
    local venv_path = vim.trim(result.stdout)
    if venv_path ~= "" then
      return venv_path
    end
  end
end

local capabilities = require("cmp_nvim_lsp").default_capabilities()

local function on_attach(_, bufnr)
  local opts = { buffer = bufnr, remap = false }

  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
  vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
  vim.keymap.set("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
  vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, opts)
  vim.keymap.set("n", "[d", vim.diagnostic.goto_next, opts)
  vim.keymap.set("n", "]d", vim.diagnostic.goto_prev, opts)
  vim.keymap.set("n", "<leader>vca", vim.lsp.buf.code_action, opts)
  vim.keymap.set("n", "<leader>vrr", vim.lsp.buf.references, opts)
  vim.keymap.set("n", "<leader>vrn", vim.lsp.buf.rename, opts)
  vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)
end

require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "pyright", "ts_ls" },
  automatic_enable = false,
})

vim.lsp.config("pyright", {
  capabilities = capabilities,
  on_attach = on_attach,
  before_init = function(_, config)
    local venv_path = get_poetry_venv()
    if venv_path then
      config.settings.python.pythonPath = venv_path .. "/bin/python"
    end
  end,
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "workspace",
      },
    },
  },
})

vim.lsp.config("ts_ls", {
  capabilities = capabilities,
  on_attach = on_attach,
})

vim.lsp.enable({ "pyright", "ts_ls" })

local cmp = require("cmp")
local cmp_select = { behavior = cmp.SelectBehavior.Select }

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
    ["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
    ["<C-y>"] = cmp.mapping.confirm({ select = true }),
    ["<C-Space>"] = cmp.mapping.complete(),
  }),
  sources = {
    { name = "nvim_lsp" },
  },
})

vim.diagnostic.config({
  virtual_text = true,
})
