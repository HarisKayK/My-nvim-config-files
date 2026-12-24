local M = {}

local lines = {
  "",
  "  Files & navigation",
  "    <leader><space>     Find files",
  "    <leader>/           Search text",
  "    <leader>e           Toggle file explorer",
  "    <leader>b           Buffers",
  "    <C-d> / <C-u>       Scroll and center",
  "    n / N               Next / previous match and center",
  "    s / S               Flash jump / treesitter",
  "",
  "  Editing",
  "    <C-/>               Toggle comment",
  "    <leader>cf          Format file",
  "    <leader>cr          Rename symbol",
  "    <leader>ca          Code action",
  "    gd / K              Definition / hover docs",
  "    [i / ]i             Block boundaries",
  "    vii / vai           Select code block",
  "",
  "  Run & debug",
  "    <F5>                Run code / continue debugger",
  "    <leader>rc          Run code with arguments",
  "    <leader>rr          Re-run with last arguments",
  "    <leader>db          Toggle breakpoint",
  "    <leader>dc          Start / continue debugger",
  "    <F10> / <F11> / <F12>  Step over / into / out",
  "    <leader>du          Toggle debug UI",
  "    <leader>dt          Terminate debugger",
  "    :CMakeInit          Create CMakeLists.txt",
  "",
  "  Appearance & tools",
  "    <leader>uC          Pick colorscheme (saved automatically)",
  "    <leader>?           Show this list",
  "    <leader>cp          Open color picker",
  "    <leader>ot          Toggle opencode panel",
  "    :DBUI               Database explorer",
  "    :LiveServerStart    Start live server",
  "    :Hdd                Open external drive",
  "",
}

function M.show()
  Snacks.win({
    text = lines,
    width = 0.6,
    height = 0.8,
    border = "rounded",
    title = " Shortcuts ",
    title_pos = "center",
    keys = {
      q = "close",
      ["<Esc>"] = "close",
    },
  })
end

return M
