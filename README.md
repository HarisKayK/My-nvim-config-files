# MY NVIM CONFURATION

## Works well with neovide (Graphical interface for nvim)

A personal [LazyVim](https://www.lazyvim.org/)-based Neovim setup built on [lazy.nvim](https://github.com/folke/lazy.nvim), with an integrated code runner, auto-building debuggers, AI assistants.

## Requirements

- Neovim 0.10+ and `git`
- A Nerd Font (e.g. JetBrainsMono Nerd Font) for icons and the dashboard header
- Optional, depending on what you use: `python3`, `gcc`/`g++`, `cmake`, `make`, `cargo`, `gdb`, `clang-format`, and [Neovide](https://neovide.dev/)

## Setup

```sh
git clone <this-repo> ~/.config/nvim
nvim
```

`lazy.nvim` bootstraps itself on first launch. Afterwards:

- `:Lazy sync` / `:Lazy update` — install or update plugins (`lazy-lock.json` pins versions)
- `:Mason` — install LSPs, formatters, and DAP adapters (`codelldb`, `debugpy`)
- `:TSUpdate` — update treesitter parsers

## Central configuration

`lua/config/settings.lua` is the main switchboard; most behavior can be changed there without touching plugin specs:

| Setting                    | Default                       | Purpose                                                                                                 |
| -------------------------- | ----------------------------- | ------------------------------------------------------------------------------------------------------- |
| `theme`                    | `tokyonight-night`            | Startup colorscheme                                                                                     |
| `indent`                   | `2`                           | Tab/shift width with `expandtab`                                                                        |
| `relative_numbers`, `wrap` | `true`                        | Editor display options                                                                                  |
| `transparent`              | `false`                       | Transparent backgrounds in supported themes                                                             |
| `auto_save`                | `true`                        | Save on `InsertLeave` / `TextChanged`                                                                   |
| `format_on_save`           | `true`                        | Sets `vim.g.autoformat`                                                                                 |
| `inlay_hints`              | `false`                       | LSP inlay hints                                                                                         |
| `external_drive`           | `/run/media/haris/New Volume` | Target for `:Hdd`                                                                                       |
| `features`                 | all `true`                    | Toggle `runner`, `dap`, `copilot`, `opencode`, `color_picker`, `database`, `live_server`, `vim_be_good` |
| `neovide`                  | JetBrainsMono Nerd Font:h16   | Font and cursor/scroll animation lengths                                                                |

The active colorscheme is persisted to `stdpath("data")/colorscheme` on every `ColorScheme` event and restored on startup, so `<leader>uC` changes survive restarts.

## Layout

```text
init.lua                      Neovide settings + lazy bootstrap
lazyvim.json                  Enabled LazyVim extras
lua/config/                   settings, options, keymaps, autocmds, lazy
lua/plugins/                  plugin specs (ui, tools, themes, langs, editing, dap, ai)
lua/features/                 code runner, DAP configs & keys, shortcuts cheat sheet
lua/lush_theme/nocturne.lua   custom Lush theme definition
colors/nocturne.lua           compiled colorscheme entry point
```

## Features

- **Languages**: Treesitter for C/C++, Rust, RON, TOML, Python, Lua, Vim, Markdown; `clangd` (system-installed), `rustaceanvim`, `clang-format` via conform.nvim, plus LazyVim extras for LuaSnip, Prettier, JSON, Python, Rust, TypeScript, Svelte, Tailwind, clangd, and mini-indentscope.
- **Code runner** (`lua/features/runner.lua`): runs the current file in a Snacks terminal, auto-detecting Python (respects `VIRTUAL_ENV`, `CONDA_PREFIX`, and `.venv`), Rust (`Cargo.toml` or standalone `rustc`), CMake, or Make; single C/C++ files compile with `gcc`/`g++` (`-std=c11`/`-std=c++20`, `-Wall -Wextra`), and multiple C/C++ files in one directory auto-generate a `CMakeLists.txt` (also available via `:CMakeInit`).
- **Debugging** (`lua/features/dap.lua`): `codelldb`, `gdb`, and `debugpy` adapters with auto-built debug binaries for C/C++ and Rust, `.vscode/launch.json` support, DAP UI, and virtual text.
- **Themes**: 16 bundled colorschemes plus the custom `nocturne` Lush theme; switch anytime with `<leader>uC`.
- **AI**: GitHub Copilot inline suggestions and `opencode.nvim` with a side terminal and ask/action commands.
- **Tools**: `vim-dadbod-ui` database explorer, `live-server.nvim`, `ccc.nvim` color picker/converter/highlighter, `nvim-surround` (`gS` in visual mode), `vim-be-good`.
- **UI**: Snacks dashboard/file explorer/picker/notifications, minimal lualine separators, noice command-line popup, custom `:Shortcuts` cheat sheet.
- **Neovide**: custom font, reduced cursor/scroll animation, and `<A-CR>` to toggle fullscreen.

## Key mappings

Press `<leader>?` or run `:Shortcuts` for the full in-editor cheat sheet (LazyVim's `<leader>` is Space).

| Key                                        | Action                                                 |
| ------------------------------------------ | ------------------------------------------------------ |
| `<F5>`                                     | Run code, or continue the active debug session         |
| `<leader>rc` / `<leader>rr`                | Run code with arguments / re-run with last arguments   |
| `<leader>?`                                | Show shortcuts window                                  |
| `<leader>uC`                               | Pick colorscheme (saved automatically)                 |
| `<leader>cp` / `<leader>cc` / `<leader>ch` | Color picker / convert / toggle highlighter            |
| `<leader>ot`                               | Toggle opencode side panel                             |
| `<leader>oa` / `<leader>os`                | Ask opencode about cursor/selection / opencode actions |
| `<leader>hs` / `<leader>hx`                | Start / stop live server (port 8080)                   |
| `<C-/>` / `<C-_>`                          | Toggle comment                                         |
| `<C-d>` / `<C-u>`, `n` / `N`               | Scroll or jump and center                              |
| `<F9>` / `<leader>dB`                      | Toggle breakpoint / conditional breakpoint             |
| `<F10>` / `<F11>` / `<F12>`                | Step over / into / out                                 |
| `<S-F5>` / `<leader>dt`                    | Terminate debugger                                     |
| `<M-l>` / `<M-]>` / `<M-[>`                | Accept / next / previous Copilot suggestion            |
| `<A-CR>` (Neovide)                         | Toggle fullscreen                                      |

LazyVim's standard mappings also apply, including `<leader><space>` (find files), `<leader>/` (search), `<leader>e` (explorer), `<leader>db` / `<leader>dc` / `<leader>du` (debug), `<leader>cf` (format), and `<leader>ca` (code action).

## Commands

| Command         | Description                                                                                |
| --------------- | ------------------------------------------------------------------------------------------ |
| `:Shortcuts`    | Show the shortcuts cheat sheet                                                             |
| `:CMakeInit`    | Generate `CMakeLists.txt` for the current directory                                        |
| `:Hdd [subdir]` | `cd` into `settings.external_drive` (optionally a subdirectory), with directory completion |
| `:DBUI`         | Open the database UI                                                                       |
| `:VimBeGood`    | Start the vim-be-good training game                                                        |
