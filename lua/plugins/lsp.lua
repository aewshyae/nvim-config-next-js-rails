return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "saghen/blink.cmp" },
  config = function()
    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    })

    vim.lsp.enable({ "vtsls", "ruby_lsp" })

    vim.diagnostic.config({ virtual_text = true, severity_sort = true })

    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ev)
        local map = function(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        map("gd", vim.lsp.buf.definition, "LSP definition")
        map("<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Format")
      end,
    })
  end,
}
