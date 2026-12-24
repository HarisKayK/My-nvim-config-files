local settings = require("config.settings")

return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",
      transparent = settings.transparent,
    },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
    },
  },
  {
    "sainnhe/everforest",
    lazy = false,
    priority = 1000,
    init = function()
      vim.g.everforest_background = "medium"
      vim.g.everforest_better_performance = 1
    end,
  },
  {
    "Yazeed1s/oh-lucy.nvim",
    lazy = false,
    priority = 1000,
  },
  {
    "e-q/okcolors.nvim",
    name = "okcolors",
    lazy = false,
    priority = 1000,
  },
  {
    "ferrissushi/ferriouscolor.nvim",
    name = "ferriouscolor",
    lazy = false,
    priority = 1000,
  },
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    config = true,
  },
  {
    "andreasvc/vim-256noir",
    name = "256noir",
    lazy = false,
    priority = 1000,
  },
  {
    "metalelf0/black-metal-theme-neovim",
    lazy = false,
    priority = 1000,
    config = function()
      require("black-metal").setup({ trve = true })
    end,
  },
  {
    "slugbyte/lackluster.nvim",
    lazy = false,
    priority = 1000,
  },
  {
    "aktersnurra/no-clown-fiesta.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      theme = "dark",
      transparent = settings.transparent,
    },
  },
  {
    "rktjmp/lush.nvim",
    lazy = false,
    priority = 1000,
    cmd = { "Lushify", "Lush" },
  },
  {
    "anAcc22/sakura.nvim",
    lazy = false,
    priority = 1000,
    dependencies = "rktjmp/lush.nvim",
  },
  {
    "olivercederborg/poimandres.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("poimandres").setup({})
    end,
  },
  {
    "xero/miasma.nvim",
    lazy = false,
    priority = 1000,
  },
  {
    "thesimonho/kanagawa-paper",
    branch = "neovim",
    lazy = false,
    priority = 1000,
    opts = {},
  },
}
