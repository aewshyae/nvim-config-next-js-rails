return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file tree" },
    { "<leader>E", "<cmd>NvimTreeFindFile<cr>", desc = "Find current file in tree" },
  },
  opts = {},
}
