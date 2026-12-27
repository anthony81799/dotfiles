-- Neotest: video pattern (run/output/summary/suite) extended to every language
-- with a real test suite in use. Rust adapter is built into rustaceanvim
-- (do not add the archived neotest-rust plugin).
local neotest = require("neotest")

local function python_path()
	for _, dir in ipairs({ vim.fn.getcwd(), vim.fn.expand("%:p:h") }) do
		local candidate = dir .. "/.venv/bin/python"
		if vim.fn.executable(candidate) == 1 then
			return candidate
		end
	end
	return "python"
end

neotest.setup({
	adapters = {
		require("neotest-python")({
			runner = "pytest",
			python = python_path,
			dap = { justMyCode = false },
		}),
		require("neotest-golang")({
			dap_mode = "manual",
			dap_manual_config = {
				type = "delve",
				request = "launch",
				mode = "test",
			},
		}),
		require("rustaceanvim.neotest"),
		require("neotest-vitest")({}),
		require("neotest-jest")({}),
	},
	summary = {
		open_on_run = false,
	},
})

vim.keymap.set("n", "<leader>tr", function()
	neotest.run.run()
end, { desc = "Test: run nearest" })
vim.keymap.set("n", "<leader>tf", function()
	neotest.run.run(vim.fn.expand("%"))
end, { desc = "Test: run file" })
vim.keymap.set("n", "<leader>ti", function()
	neotest.output.open({ enter = true })
end, { desc = "Test: output" })
vim.keymap.set("n", "<leader>ts", function()
	neotest.summary.toggle()
end, { desc = "Test: summary" })
vim.keymap.set("n", "<leader>ta", function()
	neotest.run.run({ suite = true })
end, { desc = "Test: run suite" })
vim.keymap.set("n", "<leader>tD", function()
	neotest.run.run({ strategy = "dap" })
end, { desc = "Test: debug nearest" })
vim.keymap.set("n", "<leader>tx", function()
	neotest.run.stop()
end, { desc = "Test: stop" })
