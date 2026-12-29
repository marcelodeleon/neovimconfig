local conform = require("conform")

conform.setup({
  formatters_by_ft = {
    python = { "isort", "black" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
  },
})

vim.keymap.set("n", "<leader>p", function()
  conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
