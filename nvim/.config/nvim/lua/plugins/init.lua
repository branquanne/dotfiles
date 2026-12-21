return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "python",
        "c",
        "cpp",
        "toml",
        "yaml",
        "json",
        "java",
        "make",
        "cmake",
        "rust",
        "go",
        "gomod",
        "zig",
        "lua",
        "vim",
        "vimdoc",
        "bash",
        "javascript",
        "typescript",
        "tsx",
        "html",
        "css",
        "markdown",
        "markdown_inline",
        "dockerfile",
        "sql",
        "git_config",
        "gitcommit",
        "gitignore",
        "gitattributes",
        "git_rebase",
        "diff",
        "checkmake",
        "hadolint",
        "shellcheck",
        "golangci-lint",
        "java-debug-adapter",
        "java-test",
      },
    },
  },
}
