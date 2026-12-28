-- DAP setup: adapters are installed by mason-nvim-dap (names below are nvim-dap
-- adapter names, mapped to Mason packages debugpy/codelldb/delve/js-debug-adapter/bash-debug-adapter).
local dap = require("dap")

require("mason-nvim-dap").setup({
	ensure_installed = { "python", "codelldb", "delve", "js", "bash" },
	handlers = {},
})

-- mason-nvim-dap installs js-debug-adapter but registers no adapters for it; wire them up manually.
do
	local ok, registry = pcall(require, "mason-registry")
	if ok and registry.has_package("js-debug-adapter") then
		local js_debug = registry.get_package("js-debug-adapter"):get_install_path()
			.. "/js-debug/src/dapDebugServer.js"
		for _, type in ipairs({ "pwa-node", "pwa-chrome", "pwa-msedge", "node-terminal", "pwa-extensionHost" }) do
			dap.adapters[type] = {
				type = "server",
				host = "::1",
				port = "${port}",
				executable = {
					command = "node",
					args = { js_debug, "${port}" },
				},
			}
		end
	end
end

require("dap-view").setup({
	auto_toggle = true,
	virtual_text = { enabled = true },
})

-- Signs (terminal palette, matching lsp.lua diagnostic colors)
vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#ea6962", bold = true })
vim.api.nvim_set_hl(0, "DapLogPoint", { fg = "#d8a657" })
vim.api.nvim_set_hl(0, "DapStopped", { fg = "#a9b665", bold = true })
vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
vim.fn.sign_define("DapBreakpointCondition", { text = "●", texthl = "DapLogPoint", linehl = "", numhl = "" })
vim.fn.sign_define("DapLogPoint", { text = "●", texthl = "DapLogPoint", linehl = "", numhl = "" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped", linehl = "Visual", numhl = "" })
vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DapBreakpoint", linehl = "", numhl = "" })

local function input_program()
	return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
end

local function input_args()
	local args = vim.fn.input("Arguments: ")
	if args == "" then
		return {}
	end
	return vim.split(args, " ")
end

local function pick_pid()
	return require("dap.utils").pick_process({
		filter = function(procs)
			return vim.tbl_filter(function(p)
				return not vim.startswith(p.name, "code") and not vim.startswith(p.name, "nvim")
			end, procs)
		end,
	})
end

local codelldb_launch = {
	name = "Launch executable (prompt)",
	type = "codelldb",
	request = "launch",
	program = input_program,
	args = input_args,
	cwd = "${workspaceFolder}",
	stopOnEntry = false,
	runInTerminal = false,
}
local codelldb_attach = {
	name = "Attach to process",
	type = "codelldb",
	request = "attach",
	pid = pick_pid,
	cwd = "${workspaceFolder}",
	stopOnEntry = false,
}
for _, ft in ipairs({ "c", "cpp", "cuda" }) do
	dap.configurations[ft] = { codelldb_launch, codelldb_attach }
end

-- Rust: rustaceanvim autoloads debuggable configurations on attach; this is a fallback.
dap.configurations.rust = {
	{
		name = "Rust launch (prompt)",
		type = "codelldb",
		request = "launch",
		program = input_program,
		args = input_args,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		runInTerminal = false,
	},
}

local function python_path()
	for _, dir in ipairs({ vim.fn.getcwd(), vim.fn.expand("%:p:h") }) do
		local candidate = dir .. "/.venv/bin/python"
		if vim.fn.executable(candidate) == 1 then
			return candidate
		end
	end
	return "python"
end
dap.configurations.python = {
	{
		name = "Python: launch file",
		type = "python",
		request = "launch",
		program = "${file}",
		console = "integratedTerminal",
		justMyCode = false,
		stopOnEntry = false,
		pythonPath = python_path,
		cwd = "${workspaceFolder}",
	},
	{
		name = "Python: attach",
		type = "python",
		request = "attach",
		connect = { host = "127.0.0.1", port = 5678 },
		justMyCode = false,
	},
}

dap.configurations.go = {
	{
		name = "Go: launch package",
		type = "delve",
		request = "launch",
		program = "${fileDirname}",
		cwd = "${workspaceFolder}",
		mode = "debug",
	},
	{
		name = "Go: test package",
		type = "delve",
		request = "launch",
		program = "${workspaceFolder}",
		cwd = "${workspaceFolder}",
		mode = "test",
	},
	{
		name = "Go: launch file",
		type = "delve",
		request = "launch",
		program = "${file}",
		cwd = "${workspaceFolder}",
		mode = "debug",
	},
}

local js_configs = {
	{
		name = "Node: launch file",
		type = "pwa-node",
		request = "launch",
		program = "${file}",
		cwd = "${workspaceFolder}",
		runtimeExecutable = "node",
		sourceMaps = true,
		skipFiles = { "<node_internals>/**" },
		console = "integratedTerminal",
	},
	{
		name = "Chrome: launch (Vite dev server)",
		type = "pwa-chrome",
		request = "launch",
		url = "http://localhost:5173",
		webRoot = "${workspaceFolder}",
		sourceMaps = true,
	},
}
for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte" }) do
	dap.configurations[ft] = js_configs
end

-- bash-debug-adapter crashes without pathBashdb; point it at the bundled bashdb_dir.
local bashdb_dir = ""
do
	local ok, registry = pcall(require, "mason-registry")
	if ok and registry.has_package("bash-debug-adapter") then
		bashdb_dir = registry.get_package("bash-debug-adapter"):get_install_path() .. "/extension/bashdb_dir"
	end
end
local bash_configs = {
	{
		name = "Bash: launch file",
		type = "bash",
		request = "launch",
		program = "${file}",
		cwd = "${workspaceFolder}",
		args = {},
		argsString = "",
		env = {},
		pathBash = "bash",
		pathBashdb = bashdb_dir .. "/bashdb",
		pathBashdbLib = bashdb_dir,
		pathCat = "cat",
		pathMkfifo = "mkfifo",
		pathPkill = "pkill",
	},
}
dap.configurations.sh = bash_configs
dap.configurations.bash = bash_configs

-- nvim-dap reads .vscode/launch.json automatically on demand; just extend its
-- type-to-filetype mapping for the JS/TS family filetypes Mason doesn't cover.
local vscode = require("dap.ext.vscode")
local js_filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "svelte" }
vscode.type_to_filetypes["pwa-node"] = js_filetypes
vscode.type_to_filetypes["pwa-chrome"] = js_filetypes

-- Trusted project-local overrides: .nvim-dap.lua in cwd, after a confirm prompt.
local project_dap = vim.fn.getcwd() .. "/.nvim-dap.lua"
if vim.fn.filereadable(project_dap) == 1 then
	if vim.fn.confirm("Load project DAP config (.nvim-dap.lua)?", "&Yes\n&No", 2) == 1 then
		local ok, err = pcall(dofile, project_dap)
		if not ok then
			vim.notify("Failed to load .nvim-dap.lua: " .. tostring(err), vim.log.levels.ERROR)
		end
	end
end

-- Keymaps: F-keys (VS Code style) plus <leader>B…; <leader>d stays diagnostics (lsp.lua).
vim.keymap.set("n", "<F5>", function()
	dap.continue()
end, { desc = "Debug: continue" })
vim.keymap.set("n", "<F9>", function()
	dap.toggle_breakpoint()
end, { desc = "Debug: toggle breakpoint" })
vim.keymap.set("n", "<F10>", function()
	dap.step_over()
end, { desc = "Debug: step over" })
vim.keymap.set("n", "<F11>", function()
	dap.step_into()
end, { desc = "Debug: step into" })
vim.keymap.set("n", "<S-F11>", function()
	dap.step_out()
end, { desc = "Debug: step out" })

vim.keymap.set("n", "<leader>Bb", function()
	dap.toggle_breakpoint()
end, { desc = "Debug: toggle breakpoint" })
vim.keymap.set("n", "<leader>Bc", function()
	dap.continue()
end, { desc = "Debug: continue" })
vim.keymap.set("n", "<leader>Bi", function()
	dap.step_into()
end, { desc = "Debug: step into" })
vim.keymap.set("n", "<leader>Bo", function()
	dap.step_over()
end, { desc = "Debug: step over" })
vim.keymap.set("n", "<leader>BO", function()
	dap.step_out()
end, { desc = "Debug: step out" })
vim.keymap.set("n", "<leader>Bl", function()
	dap.run_last()
end, { desc = "Debug: run last" })
vim.keymap.set("n", "<leader>Bx", function()
	dap.terminate()
end, { desc = "Debug: terminate" })
vim.keymap.set("n", "<leader>Bt", function()
	require("dap-view").toggle()
end, { desc = "Debug: toggle dap-view" })
vim.keymap.set("n", "<leader>Bh", function()
	require("dap-view").hover()
end, { desc = "Debug: hover value" })
vim.keymap.set("n", "<leader>Be", function()
	vim.ui.input({ prompt = "Evaluate: " }, function(expr)
		if expr and expr ~= "" then
			require("dap").repl.execute(expr)
		end
	end)
end, { desc = "Debug: evaluate expression" })
