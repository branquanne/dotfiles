require("nvchad.configs.lspconfig").defaults()

-- jdtls is enabled by nvim-java (see lua/plugins/init.lua)
local servers = {
  "html",
  "cssls",
  "clangd", -- C/C++
  "bashls", -- bash
  "pyright", -- python types/completion
  "ruff", -- python lint
  "ts_ls", -- javascript/typescript
  "rust_analyzer", -- rust (from rustup)
}
vim.lsp.enable(servers)

-- read :h vim.lsp.config for changing options of lsp servers
