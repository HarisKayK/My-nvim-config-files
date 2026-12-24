local neovide = require("config.settings").neovide

if vim.g.neovide then
  vim.o.guifont = neovide.font
  vim.g.neovide_cursor_animation_length = neovide.cursor_animation_length
  vim.g.neovide_scroll_animation_length = neovide.scroll_animation_length
end

require("config.lazy")
