return {
  { "nvim-neo-tree/neo-tree.nvim", enabled = false }, -- mini.files instead

  { "saghen/blink.cmp", opts = { signature = { enabled = true }, keymap = { preset = "enter" } } },

  { "ibhagwan/fzf-lua", opts = { git_icons = false } },

  { "folke/snacks.nvim", opts = { scroll = { enabled = false } } },

  {
    "nvim-mini/mini.files",
    keys = {
      { "<leader>e", function() require("mini.files").open(vim.api.nvim_buf_get_name(0), true) end, desc = "Files (current file's dir)" },
      { "<leader>E", function() require("mini.files").open(vim.uv.cwd(), true) end, desc = "Files (cwd)" },
      { "<leader>fm", function() require("mini.files").open(LazyVim.root(), true) end, desc = "Files (root)" },
    },
  },

  -- vim-surround style mappings
  {
    "nvim-mini/mini.surround",
    opts = {
      mappings = {
        add = "ys",
        delete = "ds",
        replace = "cs",
        find = "",
        find_left = "",
        highlight = "",
        update_n_lines = "",
      },
    },
  },
}
