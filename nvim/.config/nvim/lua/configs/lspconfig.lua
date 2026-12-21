require("nvchad.configs.lspconfig").defaults()

local servers = {
  "pyright",
  "ruff",
  "clangd",
  "taplo",
  "yamlls",
  "gopls",
  "zls",
  "bashls",
  "lua_ls",
  "ts_ls",
  "html",
  "cssls",
  "jsonls",
  "marksman",
  "dockerls",
  "neocmake",
}
vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers
