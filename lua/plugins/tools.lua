local settings = require("config.settings")

return {
  {
    "kristijanhusak/vim-dadbod-ui",
    enabled = settings.features.database,
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    dependencies = {
      { "tpope/vim-dadbod", lazy = true },
      {
        "kristijanhusak/vim-dadbod-completion",
        ft = { "sql", "mysql", "plsql" },
        lazy = true,
      },
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
    end,
  },
  {
    "barrett-ruth/live-server.nvim",
    enabled = settings.features.live_server,
    cmd = { "LiveServerStart", "LiveServerStop" },
    init = function()
      vim.g.live_server = { port = 8080 }
    end,
    keys = {
      { "<leader>hs", "<cmd>LiveServerStart<cr>", desc = "Start live server" },
      { "<leader>hx", "<cmd>LiveServerStop<cr>", desc = "Stop live server" },
    },
  },
  {
    "ThePrimeagen/vim-be-good",
    enabled = settings.features.vim_be_good,
    cmd = "VimBeGood",
  },
}
