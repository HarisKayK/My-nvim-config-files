local settings = require("config.settings")
local dap = require("features.dap")

if not settings.features.dap then
  return {}
end

return {
  {
    "jay-babu/mason-nvim-dap.nvim",
    opts = {
      ensure_installed = { "codelldb", "debugpy" },
      automatic_installation = true,
      handlers = {
        codelldb = function(config)
          local codelldb = vim.fn.stdpath("data") .. "/mason/bin/codelldb"
          config.adapters = {
            type = "server",
            port = "${port}",
            host = "127.0.0.1",
            executable = {
              command = vim.fn.executable(codelldb) == 1 and codelldb or "codelldb",
              args = { "--port", "${port}" },
            },
          }
          require("mason-nvim-dap").default_setup(config)
        end,
      },
    },
  },
  {
    "theHamsta/nvim-dap-virtual-text",
    opts = {
      enabled = true,
      enabled_commands = true,
      highlight_changed_variables = true,
      show_stop_reason = true,
      virt_text_pos = "eol",
    },
  },
  {
    "rcarriga/nvim-dap-ui",
    opts = {
      icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
      layouts = {
        {
          elements = {
            { id = "scopes", size = 0.35 },
            { id = "breakpoints", size = 0.20 },
            { id = "stacks", size = 0.25 },
            { id = "watches", size = 0.20 },
          },
          size = 40,
          position = "left",
        },
        {
          elements = {
            { id = "repl", size = 0.60 },
            { id = "console", size = 0.40 },
          },
          size = 10,
          position = "bottom",
        },
      },
      floating = {
        border = "rounded",
        mappings = { close = { "q", "<Esc>" } },
      },
    },
    config = function(_, opts)
      local dap = require("dap")
      local dapui = require("dapui")
      dapui.setup(opts)
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open({})
      end
      dap.listeners.before.event_terminated["dapui_config"] = nil
      dap.listeners.before.event_exited["dapui_config"] = nil
    end,
  },
  {
    "mfussenegger/nvim-dap",
    config = function()
      if LazyVim.has("mason-nvim-dap.nvim") then
        require("mason-nvim-dap").setup(LazyVim.opts("mason-nvim-dap.nvim"))
      end
      dap.setup()
    end,
  },
}
