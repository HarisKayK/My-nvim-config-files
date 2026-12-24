local M = {}

local function find_upward(name, start_dir)
  local path = start_dir
  while path and path ~= "" do
    local target = path .. "/" .. name
    if vim.fn.filereadable(target) == 1 or vim.fn.isdirectory(target) == 1 then
      return path, target
    end
    local parent = vim.fn.fnamemodify(path, ":h")
    if parent == path then
      break
    end
    path = parent
  end
end

local function c_cpp_executable()
  local file = vim.fn.expand("%:p")
  local dir = vim.fn.expand("%:p:h")
  local dap = require("dap")

  if file == "" then
    vim.notify("No file open to debug", vim.log.levels.ERROR, { title = "Debugger" })
    return dap.ABORT
  end

  local cmake_root, cmake_path = find_upward("CMakeLists.txt", dir)
  if cmake_root and cmake_path then
    vim.notify("Building CMake project in Debug mode", vim.log.levels.INFO, { title = "Debugger" })
    local build = ("cmake -B %s/build -DCMAKE_BUILD_TYPE=Debug && cmake --build %s/build"):format(
      vim.fn.shellescape(cmake_root),
      vim.fn.shellescape(cmake_root)
    )
    local res = vim.fn.system(build)
    if vim.v.shell_error ~= 0 then
      vim.notify("CMake build failed:\n" .. res, vim.log.levels.ERROR, { title = "Debugger" })
      return dap.ABORT
    end
    for _, line in ipairs(vim.fn.readfile(cmake_path)) do
      local target = line:match("add_executable%s*%(%s*([%w_%-]+)")
      if target and vim.fn.executable(cmake_root .. "/build/" .. target) == 1 then
        return cmake_root .. "/build/" .. target
      end
    end
    for _, exec in ipairs(vim.fn.globpath(cmake_root .. "/build", "*", false, true)) do
      if vim.fn.executable(exec) == 1 and not exec:match("%.so") and not exec:match("%.a") and not exec:match("CMake") then
        return exec
      end
    end
  end

  local make_root = find_upward("Makefile", dir)
  if make_root then
    vim.notify("Building with Makefile", vim.log.levels.INFO, { title = "Debugger" })
    local res = vim.fn.system(
      ("make -C %s CFLAGS='-g -O0' CXXFLAGS='-g -O0'"):format(vim.fn.shellescape(make_root))
    )
    if vim.v.shell_error ~= 0 then
      vim.notify("Make failed:\n" .. res, vim.log.levels.ERROR, { title = "Debugger" })
      return dap.ABORT
    end
    for _, exec in ipairs(vim.fn.globpath(make_root, "*", false, true)) do
      if vim.fn.executable(exec) == 1 and not exec:match("%.sh") and not exec:match("Makefile") then
        return exec
      end
    end
  end

  local ft = vim.bo.filetype
  local bin = vim.fn.expand("%:p:r")
  local compiler = ft == "c" and "gcc" or "g++"
  local std = ft == "c" and "" or "-std=c++20"
  local sources = vim.fn.globpath(dir, ft == "c" and "*.c" or "*.cpp", false, true)
  if #sources == 0 then
    sources = { file }
  end

  local escaped = vim.tbl_map(vim.fn.shellescape, sources)
  vim.notify("Compiling with debug symbols", vim.log.levels.INFO, { title = "Debugger" })
  local cmd = ("%s -g -O0 %s %s -o %s"):format(compiler, std, table.concat(escaped, " "), vim.fn.shellescape(bin))
  local out = vim.fn.system(cmd)
  if vim.v.shell_error ~= 0 then
    vim.notify("Compilation failed:\n" .. out, vim.log.levels.ERROR, { title = "Debugger" })
    return dap.ABORT
  end
  return bin
end

local function rust_executable()
  local dir = vim.fn.expand("%:p:h")
  local cargo_root = find_upward("Cargo.toml", dir)
  if cargo_root then
    vim.notify("Building Cargo project in Debug mode", vim.log.levels.INFO, { title = "Debugger" })
    local res = vim.fn.system(
      ("cargo build --manifest-path %s/Cargo.toml"):format(vim.fn.shellescape(cargo_root))
    )
    if vim.v.shell_error ~= 0 then
      vim.notify("Cargo build failed:\n" .. res, vim.log.levels.ERROR, { title = "Debugger" })
      return require("dap").ABORT
    end
    local crate = vim.fn.fnamemodify(cargo_root, ":t")
    for _, line in ipairs(vim.fn.readfile(cargo_root .. "/Cargo.toml")) do
      local name = line:match('^name%s*=%s*"([^"]+)"')
      if name then
        crate = name
        break
      end
    end
    local bin = cargo_root .. "/target/debug/" .. crate
    if vim.fn.executable(bin) == 1 then
      return bin
    end
  end
  return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
end

local function python_path()
  for _, root in ipairs({ vim.env.VIRTUAL_ENV, vim.env.CONDA_PREFIX }) do
    if root and vim.fn.executable(root .. "/bin/python") == 1 then
      return root .. "/bin/python"
    end
  end
  local venv = find_upward(".venv", vim.fn.expand("%:p:h"))
  if venv and vim.fn.executable(venv .. "/.venv/bin/python") == 1 then
    return venv .. "/.venv/bin/python"
  end
  return "python3"
end

local function split_args()
  local input = vim.fn.input("Arguments: ")
  return vim.split(input, " +", { trimempty = true })
end

function M.setup()
  local dap = require("dap")

  dap.listeners.after.event_terminated["dapui_status"] = function()
    vim.notify("Debugging session terminated", vim.log.levels.INFO, { title = "Debugger" })
  end
  dap.listeners.after.event_exited["dapui_status"] = function(_, body)
    local code = (body and body.exitCode) or 0
    vim.notify(("Process exited with code %d"):format(code), vim.log.levels.INFO, { title = "Debugger" })
  end

  vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })
  for name, sign in pairs(LazyVim.config.icons.dap) do
    sign = type(sign) == "table" and sign or { sign }
    vim.fn.sign_define("Dap" .. name, {
      text = sign[1],
      texthl = sign[2] or "DiagnosticInfo",
      linehl = sign[3],
      numhl = sign[3],
    })
  end

  local vscode = require("dap.ext.vscode")
  local ok_json, json = pcall(require, "plenary.json")
  if ok_json then
    vscode.json_decode = function(str)
      return vim.json.decode(json.json_strip_comments(str))
    end
  end
  if vim.fn.filereadable(".vscode/launch.json") == 1 then
    pcall(vscode.load_launchjs, nil, { codelldb = { "c", "cpp", "rust", "zig" }, debugpy = { "python" } })
  end

  local codelldb = vim.fn.stdpath("data") .. "/mason/bin/codelldb"
  local codelldb_cmd = vim.fn.executable(codelldb) == 1 and codelldb or "codelldb"
  dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    host = "127.0.0.1",
    executable = { command = codelldb_cmd, args = { "--port", "${port}" } },
  }
  dap.adapters.gdb = {
    type = "executable",
    command = "gdb",
    args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
  }

  local debugpy = vim.fn.stdpath("data") .. "/mason/bin/debugpy-adapter"
  local debugpy_cmd = vim.fn.executable(debugpy) == 1 and debugpy or "debugpy-adapter"
  dap.adapters.python = function(cb, config)
    if config.request == "attach" then
      local connect = config.connect or config
      cb({
        type = "server",
        port = assert(connect.port, "connect.port is required"),
        host = connect.host or "127.0.0.1",
        options = { source_filetype = "python" },
      })
    else
      cb({ type = "executable", command = debugpy_cmd, options = { source_filetype = "python" } })
    end
  end

  dap.configurations.python = {
    {
      type = "python",
      request = "launch",
      name = "Debug current file",
      program = "${file}",
      pythonPath = python_path,
      console = "integratedTerminal",
    },
    {
      type = "python",
      request = "launch",
      name = "Debug current file with args",
      program = "${file}",
      args = split_args,
      pythonPath = python_path,
      console = "integratedTerminal",
    },
    {
      type = "python",
      request = "attach",
      name = "Attach to process",
      connect = function()
        local host = vim.fn.input("Host [127.0.0.1]: ")
        host = host ~= "" and host or "127.0.0.1"
        return { host = host, port = tonumber(vim.fn.input("Port [5678]: ")) or 5678 }
      end,
    },
  }

  local cpp_configs = {
    {
      name = "Debug C/C++ (auto build)",
      type = "codelldb",
      request = "launch",
      program = c_cpp_executable,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
    {
      name = "Debug C/C++ with args",
      type = "codelldb",
      request = "launch",
      program = c_cpp_executable,
      args = split_args,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
    {
      name = "Debug C/C++ (select binary)",
      type = "codelldb",
      request = "launch",
      program = function()
        return vim.fn.input("Path to binary: ", vim.fn.getcwd() .. "/", "file")
      end,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
    {
      name = "Debug C/C++ (GDB)",
      type = "gdb",
      request = "launch",
      program = c_cpp_executable,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
    {
      name = "Attach to process",
      type = "codelldb",
      request = "attach",
      pid = require("dap.utils").pick_process,
      cwd = "${workspaceFolder}",
    },
  }
  dap.configurations.cpp = cpp_configs
  dap.configurations.c = cpp_configs

  dap.configurations.rust = {
    {
      name = "Debug Rust (Cargo)",
      type = "codelldb",
      request = "launch",
      program = rust_executable,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
    {
      name = "Debug Rust (select binary)",
      type = "codelldb",
      request = "launch",
      program = function()
        return vim.fn.input("Path to binary: ", vim.fn.getcwd() .. "/target/debug/", "file")
      end,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
  }
end

local function terminate()
  require("dap").terminate()
  pcall(function()
    require("dapui").close({})
  end)
end

function M.setup_keys()
  vim.keymap.set("n", "<F9>", function()
    require("dap").toggle_breakpoint()
  end, { desc = "Toggle breakpoint" })
  vim.keymap.set("n", "<leader>dB", function()
    require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
  end, { desc = "Breakpoint condition" })
  vim.keymap.set("n", "<F10>", function()
    require("dap").step_over()
  end, { desc = "Step over" })
  vim.keymap.set("n", "<leader>do", function()
    require("dap").step_over()
  end, { desc = "Step over" })
  vim.keymap.set("n", "<F11>", function()
    require("dap").step_into()
  end, { desc = "Step into" })
  vim.keymap.set("n", "<leader>di", function()
    require("dap").step_into()
  end, { desc = "Step into" })
  vim.keymap.set("n", "<F12>", function()
    require("dap").step_out()
  end, { desc = "Step out" })
  vim.keymap.set("n", "<leader>dO", function()
    require("dap").step_out()
  end, { desc = "Step out" })
  vim.keymap.set("n", "<S-F5>", terminate, { desc = "Terminate debugger" })
  vim.keymap.set("n", "<leader>dt", terminate, { desc = "Terminate debugger" })
end

return M
