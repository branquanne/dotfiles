-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "catppuccin",
  transparency = true,

  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
  },
}

-- Run :MasonInstallAll on a new machine to get the exact same tools everywhere.
-- (Mason installs the right binary for each OS, so this is safe to share.)
M.mason = {
  pkgs = {
    "lua-language-server",
    "stylua",
    "html-lsp",
    "css-lsp",
    "prettier",
    "clangd",
    "clang-format",
    "jdtls",
    "pyright",
    "ruff",
  },
}

M.nvdash = { load_on_startup = true }
M.ui = {
  tabufline = {
    lazyload = false,
  },
  statusline = { theme = "minimal", separator_style = "round" },
  cheatsheet = { theme = "simple" },
}

return M
