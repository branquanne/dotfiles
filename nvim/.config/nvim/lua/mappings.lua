require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- debugging (nvim-dap)
map("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "DAP toggle breakpoint" })
map("n", "<leader>dc", function() require("dap").continue() end, { desc = "DAP continue" })
map("n", "<leader>do", function() require("dap").step_over() end, { desc = "DAP step over" })
map("n", "<leader>di", function() require("dap").step_into() end, { desc = "DAP step into" })
map("n", "<leader>du", function() require("dapui").toggle() end, { desc = "DAP toggle UI" })

-- java (nvim-java)
map("n", "<leader>jr", "<cmd>JavaRunnerRunMain<CR>", { desc = "Java run main" })
map("n", "<leader>jt", "<cmd>JavaTestRunCurrentMethod<CR>", { desc = "Java test method" })
map("n", "<leader>jT", "<cmd>JavaTestRunCurrentClass<CR>", { desc = "Java test class" })
map("n", "<leader>jd", "<cmd>JavaTestDebugCurrentMethod<CR>", { desc = "Java debug test method" })
