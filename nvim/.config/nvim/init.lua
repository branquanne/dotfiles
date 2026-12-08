vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
-- base46 compiles the theme into a per-machine cache (~/.local/share/nvim/base46).
-- Rebuild it when it's missing or older than chadrc.lua — e.g. after `git pull`
-- brought in a theme change made on the other machine.
do
  local cache = vim.uv.fs_stat(vim.g.base46_cache .. "defaults")
  local chadrc = vim.uv.fs_stat(vim.fn.stdpath "config" .. "/lua/chadrc.lua")
  if not cache or (chadrc and chadrc.mtime.sec > cache.mtime.sec) then
    require("base46").load_all_highlights()
  end
end
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
