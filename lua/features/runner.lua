local M = {}

local last_args = ""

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

local function cmake_target(cmake_path)
  for _, line in ipairs(vim.fn.readfile(cmake_path)) do
    local target = line:match("add_executable%s*%(%s*([%w_%-]+)")
    if target then
      return target
    end
  end
end

local function create_cmakelists(dir, is_c)
  local name = vim.fn.fnamemodify(dir, ":t")
  if name == "" or name == "/" then
    name = "app"
  end
  name = name:gsub("[^%w_]", "_")

  local file = dir .. "/CMakeLists.txt"
  if vim.fn.filereadable(file) == 1 then
    return name
  end

  local lang = is_c and "C" or "CXX"
  local std = is_c and "11" or "20"
  local glob = is_c and "*.c" or "*.cpp"
  vim.fn.writefile({
    "cmake_minimum_required(VERSION 3.20)",
    ("project(%s %s)"):format(name, lang),
    "",
    ("set(CMAKE_%s_STANDARD %s)"):format(lang, std),
    ("set(CMAKE_%s_STANDARD_REQUIRED ON)"):format(lang),
    "set(CMAKE_EXPORT_COMPILE_COMMANDS ON)",
    "",
    ("file(GLOB SOURCES CONFIGURE_DEPENDS %s)"):format(glob),
    ("add_executable(%s ${SOURCES})"):format(name),
  }, file)
  Snacks.notify.info("Created CMakeLists.txt")
  return name
end

local function run(cmd, cwd)
  Snacks.terminal(cmd, { cwd = cwd, auto_close = false })
end

local function cmake_build_and_run(root, run_cmd)
  local build = "( out=$(cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON 2>&1 && cmake --build build 2>&1)"
    .. ' || { echo "$out"; exit 1; } ) && ln -sf build/compile_commands.json . 2>/dev/null && '
  run(build .. run_cmd, root)
end

local function python_bin(dir)
  for _, root in ipairs({ vim.env.VIRTUAL_ENV, vim.env.CONDA_PREFIX }) do
    if root and vim.fn.executable(root .. "/bin/python") == 1 then
      return root .. "/bin/python"
    end
  end
  local venv = find_upward(".venv", dir)
  if venv and vim.fn.executable(venv .. "/.venv/bin/python") == 1 then
    return venv .. "/.venv/bin/python"
  end
  return "python3"
end

local function execute(args)
  vim.cmd("silent! update")
  local ft = vim.bo.filetype
  local file = vim.fn.expand("%:p")
  local dir = vim.fn.expand("%:p:h")
  local arg_str = args ~= "" and (" " .. args) or ""

  if ft == "python" then
    run(("%s %s%s"):format(vim.fn.shellescape(python_bin(dir)), vim.fn.shellescape(file), arg_str), dir)
    return
  end

  if ft == "rust" then
    local cargo = find_upward("Cargo.toml", dir)
    if cargo then
      run("cargo run -q" .. (args ~= "" and (" -- " .. args) or ""), cargo)
    else
      local bin = vim.fn.expand("%:p:r")
      run(
        ("rustc %s -o %s && %s%s"):format(
          vim.fn.shellescape(file),
          vim.fn.shellescape(bin),
          vim.fn.shellescape(bin),
          arg_str
        ),
        dir
      )
    end
    return
  end

  local cmake_root, cmake_path = find_upward("CMakeLists.txt", dir)
  if cmake_root and cmake_path then
    local target = cmake_target(cmake_path)
    local binary = target and ("./build/" .. target)
      or "$(find build -maxdepth 2 -type f -executable ! -name '*.so*' ! -name '*.a' ! -name 'cmake*' | head -n 1)"
    cmake_build_and_run(cmake_root, binary .. arg_str)
    return
  end

  local make_root = find_upward("Makefile", dir)
  if make_root then
    run(
      (
        "make && ($(find . -maxdepth 2 -type f -executable ! -name '*.sh' ! -name 'Makefile' | head -n 1)%s"
        .. " || make run%s)"
      ):format(arg_str, args ~= "" and (" ARGS=" .. vim.fn.shellescape(args)) or ""),
      make_root
    )
    return
  end

  local cpp_files = vim.fn.globpath(dir, "*.cpp", false, true)
  local c_files = vim.fn.globpath(dir, "*.c", false, true)
  if ft == "cpp" and #cpp_files > 1 then
    local name = create_cmakelists(dir, false)
    cmake_build_and_run(dir, "./build/" .. name .. arg_str)
    return
  elseif ft == "c" and #c_files > 1 then
    local name = create_cmakelists(dir, true)
    cmake_build_and_run(dir, "./build/" .. name .. arg_str)
    return
  end

  local bin = vim.fn.expand("%:p:r")
  local cmd
  if ft == "cpp" then
    cmd = ("g++ -std=c++20 -Wall -Wextra %s -o %s && %s%s"):format(
      vim.fn.shellescape(file),
      vim.fn.shellescape(bin),
      vim.fn.shellescape(bin),
      arg_str
    )
  elseif ft == "c" then
    cmd = ("gcc -std=c11 -Wall -Wextra %s -o %s -lm && %s%s"):format(
      vim.fn.shellescape(file),
      vim.fn.shellescape(bin),
      vim.fn.shellescape(bin),
      arg_str
    )
  else
    Snacks.notify.warn("No runner for filetype: " .. ft)
    return
  end
  run(cmd, dir)
end

local function prompt(use_last)
  if use_last then
    execute(last_args)
    return
  end
  vim.ui.input({
    prompt = "Arguments: ",
    default = last_args,
  }, function(input)
    if input == nil then
      return
    end
    last_args = input:match("^%s*(.-)%s*$") or ""
    execute(last_args)
  end)
end

function M.run()
  prompt(false)
end

function M.rerun()
  prompt(true)
end

function M.smart_f5()
  local ok, dap = pcall(require, "dap")
  if ok and dap.session() then
    dap.continue()
  else
    prompt(false)
  end
end

function M.setup()
  vim.keymap.set("n", "<F5>", M.smart_f5, { desc = "Run code / continue debugger" })
  vim.keymap.set("n", "<leader>rc", M.run, { desc = "Run code" })
  vim.keymap.set("n", "<leader>rr", M.rerun, { desc = "Re-run code" })
  vim.api.nvim_create_user_command("CMakeInit", function()
    create_cmakelists(vim.fn.expand("%:p:h"), vim.bo.filetype == "c")
  end, { desc = "Create CMakeLists.txt in current directory" })
end

return M
