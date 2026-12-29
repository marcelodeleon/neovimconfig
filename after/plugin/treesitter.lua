local treesitter = require("nvim-treesitter")

local parsers = {
  "lua",
  "python",
  "javascript",
  "typescript",
  "tsx",
  "markdown",
  "markdown_inline",
}

treesitter.setup()
treesitter.install(parsers)

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
