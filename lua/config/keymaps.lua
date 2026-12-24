local settings = require("config.settings")

vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })
vim.keymap.set("n", "n", "nzz", { desc = "Next match and center" })
vim.keymap.set("n", "N", "Nzz", { desc = "Previous match and center" })

vim.keymap.set("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment" })
vim.keymap.set("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment" })
vim.keymap.set("v", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })
vim.keymap.set("v", "<C-_>", "gc", { remap = true, desc = "Toggle comment" })

vim.keymap.set("n", "<leader>uC", function()
  Snacks.picker.colorschemes()
end, { desc = "Pick colorscheme" })

vim.api.nvim_create_user_command("Shortcuts", require("features.shortcuts").show, { desc = "Show shortcuts" })
vim.keymap.set("n", "<leader>?", require("features.shortcuts").show, { desc = "Show shortcuts" })

if settings.features.runner then
  require("features.runner").setup()
end

if settings.features.dap then
  require("features.dap").setup_keys()
end
