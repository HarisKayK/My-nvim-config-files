local settings = require("config.settings")

vim.opt.expandtab = true
vim.opt.tabstop = settings.indent
vim.opt.softtabstop = settings.indent
vim.opt.shiftwidth = settings.indent
vim.opt.backupcopy = "yes"
vim.opt.number = true
vim.opt.relativenumber = settings.relative_numbers
vim.opt.wrap = settings.wrap
vim.g.autoformat = settings.format_on_save
