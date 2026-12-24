vim.opt.background = "dark"
vim.g.colors_name = "nocturne"

package.loaded["lush_theme.nocturne"] = nil

local lush = require("lush")
local theme = require("lush_theme.nocturne")
lush(theme)

vim.g.terminal_color_0 = "#121020"
vim.g.terminal_color_1 = "#e28396"
vim.g.terminal_color_2 = "#9dcb9d"
vim.g.terminal_color_3 = "#dec07c"
vim.g.terminal_color_4 = "#86a4f0"
vim.g.terminal_color_5 = "#b18cff"
vim.g.terminal_color_6 = "#7ad0d7"
vim.g.terminal_color_7 = "#a29cc4"
vim.g.terminal_color_8 = "#4d4775"
vim.g.terminal_color_9 = "#e08a72"
vim.g.terminal_color_10 = "#b5dcb5"
vim.g.terminal_color_11 = "#ead3a0"
vim.g.terminal_color_12 = "#a5baf7"
vim.g.terminal_color_13 = "#e391ca"
vim.g.terminal_color_14 = "#a0e0e5"
vim.g.terminal_color_15 = "#e9e5fa"
vim.g.terminal_color_background = "#18162a"
vim.g.terminal_color_foreground = "#cbc6e6"
