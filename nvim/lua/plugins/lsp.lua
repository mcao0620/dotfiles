return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = { mason = false }, -- from brew: Mason's needs Python >= 3.10
        -- TypeScript 7 native server; keep only parameter-name hints for literals
        tsc = {
          settings = {
            ["js/ts"] = {
              inlayHints = {
                enumMemberValues = { enabled = false },
                parameterTypes = { enabled = false },
                propertyDeclarationTypes = { enabled = false },
              },
            },
          },
        },
        yamlls = { settings = { yaml = { format = { enable = false } } } },
        buf_ls = {
          on_attach = function(client)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    },
  },

  -- gx on LSP document links (e.g. yaml `$ref`) jumps to the target inside Neovim.
  -- Built-in gx hands file:// links to macOS `open` instead.
  {
    "icholy/lsplinks.nvim",
    event = "LspAttach",
    config = function()
      require("lsplinks").setup()
      vim.keymap.set("n", "gx", require("lsplinks").gx, { desc = "Open link (LSP-aware)" })
    end,
  },

  -- markdownlint is too noisy
  { "mfussenegger/nvim-lint", opts = { linters_by_ft = { markdown = {} } } },
}
