local settings = require("config.settings")

return {
  {
    "kylechui/nvim-surround",
    version = "^4.0.0",
    event = "VeryLazy",
    init = function()
      vim.g.nvim_surround_no_visual_mappings = true
    end,
    config = function()
      require("nvim-surround").setup({})
      vim.keymap.set("x", "gS", "<Plug>(nvim-surround-visual)", { desc = "Surround selection" })
    end,
  },
  {
    "uga-rosa/ccc.nvim",
    enabled = settings.features.color_picker,
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      highlighter = {
        auto_enable = true,
        lsp = true,
      },
    },
    keys = {
      { "<leader>cp", "<cmd>CccPick<cr>", desc = "Color picker" },
      { "<leader>cc", "<cmd>CccConvert<cr>", desc = "Convert color format" },
      { "<leader>ch", "<cmd>CccHighlighterToggle<cr>", desc = "Toggle color highlighter" },
    },
  },
}
