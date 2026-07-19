local parsers = {
  "lua",
  "vim",
  "vimdoc",
  "query",
  "ruby",
  "javascript",
  "typescript",
  "tsx",
  "embedded_template",
  "html",
  "css",
  "json",
  "yaml",
  "bash",
  "markdown",
  "markdown_inline",
  "regex",
}

local highlight_filetypes = {
  "lua",
  "ruby",
  "eruby",
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "html",
  "css",
  "json",
  "yaml",
  "bash",
  "markdown",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  lazy = false,
  config = function()
    require("nvim-treesitter").install(parsers)

    vim.treesitter.language.register("embedded_template", "eruby")

    vim.api.nvim_create_autocmd("FileType", {
      pattern = highlight_filetypes,
      callback = function(ev)
        vim.treesitter.start(ev.buf)
      end,
    })
  end,
}
