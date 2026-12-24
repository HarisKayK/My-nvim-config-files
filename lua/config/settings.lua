local M = {
  theme = "tokyonight-night",
  indent = 2,
  relative_numbers = true,
  wrap = true,
  transparent = false,
  auto_save = true,
  format_on_save = true,
  inlay_hints = false,
  external_drive = "/run/media/haris/New Volume",
  dashboard = {
    header = [[
██╗  ██╗██╗  ██╗██╗  ██╗
██║  ██║██║ ██╔╝██║ ██╔╝
███████║█████═╝ █████═╝ 
██╔══██║██╔═██╗ ██╔═██╗ 
██║  ██║██║  ██╗██║  ██╗
╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝
    ]],
    recent = 4,
  },
  features = {
    runner = true,
    dap = true,
    copilot = true,
    opencode = true,
    color_picker = true,
    database = true,
    live_server = true,
    vim_be_good = true,
  },
  neovide = {
    font = "JetBrainsMono Nerd Font:h16",
    cursor_animation_length = 0.08,
    scroll_animation_length = 0.2,
  },
}

return M
