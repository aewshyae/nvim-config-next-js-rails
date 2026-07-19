return {
  "ibhagwan/fzf-lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = "FzfLua",
  keys = {
    { "<leader>ff", function() require("fzf-lua").files() end, desc = "Find files" },
    { "<leader>fg", function() require("fzf-lua").live_grep() end, desc = "Live grep" },
    { "<leader>fb", function() require("fzf-lua").buffers() end, desc = "Buffers" },
    { "<leader>fr", function() require("fzf-lua").resume() end, desc = "Resume picker" },
    { "<leader>fd", function() require("fzf-lua").diagnostics_workspace() end, desc = "Workspace diagnostics" },
    { "<leader>/", function() require("fzf-lua").grep_curbuf() end, desc = "Grep current buffer" },
  },
  opts = {},
}
