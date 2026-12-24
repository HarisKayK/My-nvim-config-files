local settings = require("config.settings")

local group = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

if settings.auto_save then
  vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
    group = group,
    callback = function()
      if vim.bo.modifiable and vim.bo.modified and not vim.bo.readonly and vim.fn.expand("%") ~= "" then
        vim.cmd("silent! update")
      end
    end,
  })
end

local theme_file = vim.fn.stdpath("data") .. "/colorscheme"
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("user_colorscheme", { clear = true }),
  callback = function(args)
    local f = io.open(theme_file, "w")
    if f then
      f:write(args.match)
      f:close()
    end
  end,
})

vim.api.nvim_create_user_command("Hdd", function(opts)
  local target = opts.args ~= "" and (settings.external_drive .. "/" .. opts.args) or settings.external_drive
  vim.cmd("cd " .. vim.fn.fnameescape(target))
end, {
  nargs = "?",
  complete = "dir",
  desc = "Change directory to external drive",
})

if vim.g.neovide then
  vim.keymap.set("n", "<A-CR>", function()
    vim.g.neovide_fullscreen = not vim.g.neovide_fullscreen
  end, { desc = "Toggle fullscreen" })
end
