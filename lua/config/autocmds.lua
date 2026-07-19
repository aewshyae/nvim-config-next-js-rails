local on_yank = (vim.hl and vim.hl.on_yank) or vim.highlight.on_yank

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    on_yank()
  end,
})
