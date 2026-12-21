-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

-- local bg = "#11100F"
---@type ChadrcConfig
local M = {}

M.base46 = {

  -- This is just a hack, theme works well
  --
  ---@diagnostic disable-next-line: assign-type-mismatch
  theme = "monokai-pro",
  ---@diagnostic disable-next-line: assign-type-mismatch
  theme_toggle = { "monokai-pro" },
  transparency = false,

  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },

    ---### Commented block makes background darker, uncomment for black background ###---
    ---
    -- TbFill = { bg = bg },
    -- TblineFill = { bg = bg },
    -- TbBufOff = { bg = bg },
    -- TbBufOffModified = { bg = bg },
    -- TbBufOffClose = { bg = bg },
    -- TbTabOff = { bg = bg },
    -- TbTabNewBtn = { bg = bg },
    -- TbTabCloseBtn = { bg = bg },
    -- TbCloseAllBufsBtn = { bg = bg },
    -- TbThemeToggleBtn = { bg = bg },
    -- TbBufOn = { bg = bg, bold = true },
    -- TbBufOnModified = { bg = bg },
    -- TbBufOnClose = { bg = bg },
    -- NvimTreeNormal = { bg = bg },
    -- NvimTreeNormalNC = { bg = bg },
    -- NvimTreeEndOfBuffer = { bg = bg },
    -- NvimTreeWinSeparator = { bg = bg },
  },
}

M.nvdash = { load_on_startup = true }
M.ui = {
  tabufline = {
    enabled = true,
    -- lazyload = true,
  },
  statusline = { enabled = true, theme = "minimal", separator_style = "round" },
  telescope = { style = "bordered" },
  cmp = {
    style = "default",
    lspkind_text = false,
  },
}

return M
