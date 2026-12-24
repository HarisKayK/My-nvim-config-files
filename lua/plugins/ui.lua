local settings = require("config.settings")

return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = settings.dashboard.header,
        },
      },
      picker = {
        layout = { preset = "default" },
      },
      explorer = {
        auto_close = false,
        replace_netrw = true,
      },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = {
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
      },
    },
  },
  {
    "folke/noice.nvim",
    opts = {
      views = {
        cmdline_popup = {
          border = { style = "rounded" },
          position = { row = 4, col = "50%" },
        },
      },
    },
  },
}
