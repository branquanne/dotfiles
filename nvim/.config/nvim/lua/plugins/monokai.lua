return {
  "loctvl842/monokai-pro.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("monokai-pro").setup({
      transparent_background = true,
      terminal_colors = true,
      devicons = true,
      styles = {
        comment = { italic = true },
        keyword = { italic = true },
        type = { italic = true },
        storageclass = { italic = true },
        structure = { italic = true },
        parameter = { italic = true },
        annotation = { italic = true },
        tag_attribute = { italic = true },
      },
      filter = "spectrum", -- classic | octagon | pro | machine | ristretto | spectrum
      day_night = {
        enable = false,
        day_filter = "pro",
        night_filter = "spectrum",
      },
      inc_search = "underline", -- underline | background
      background_clear = {
        "blink",
        "toggleterm",
        "telescope",
        "renamer",
        "notify",
        "bufferline",
        "neo-tree",
      },
      plugins = {
        bufferline = {
          -- underline_selected = true,
          -- underline_visible = true,
          -- underline_fill = true,
          bold = true,
        },
        indent_blankline = {
          context_highlight = "default", -- default | pro
          context_start_underline = false,
        },
      },
      override = function(c)
        return {
          -- popup background + border
          BlinkCmpMenu = { bg = "#101014" },
          BlinkCmpMenuBorder = { fg = "#5b595c", bg = "none" },
          -- the highlighted row (the lighter grey bar)
          BlinkCmpMenuSelection = { bg = "#2a2a33" },
          -- fallback groups in case blink inherits from these
          Pmenu = { bg = "#101014" },
          PmenuSel = { bg = "#2a2a33" },
          NormalFloat = { bg = "#101014" },
          FloatBorder = { fg = "#5b595c", bg = "none" },
        }
      end,
    })
    vim.cmd.colorscheme("monokai-pro")
  end,
}
