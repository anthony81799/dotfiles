-- OpenCode integration (opencode.nvim v2 branch):
-- Neovim runs an editor WebSocket server and writes ~/.claude/ide/<port>.lock;
-- the TUI dials it when it starts in this directory. Killed/crashed Neovims
-- leave stale locks behind and the TUI may dial a dead pid first, so prune
-- locks whose pid is gone before plugin/editor.lua starts our server.
do
	local ide_dir = vim.fs.joinpath(vim.uv.os_homedir(), ".claude", "ide")
	local ok, iter = pcall(vim.fs.dir, ide_dir, { depth = 1 })
	if ok and iter then
		for name in iter do
			if name:match("^%d+%.lock$") then
				local path = vim.fs.joinpath(ide_dir, name)
				local read_ok, lock = pcall(function()
					return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
				end)
				local pid = read_ok and lock.pid or nil
				local dead = type(pid) ~= "number"
				if not dead then
					local kill_ok, res, err = pcall(vim.uv.kill, pid, 0)
					dead = kill_ok and res ~= 0 and tostring(err):find("ESRCH", 1, true) ~= nil
				end
				if dead then
					pcall(vim.uv.fs_unlink, path)
				end
			end
		end
	end
end
local opencode_cmd = "opencode"
local snacks_terminal_opts = {
	win = {
		position = "right",
		enter = false,
	},
}

vim.keymap.set({ "n", "t" }, "<C-.>", function()
	require("snacks.terminal").toggle(opencode_cmd, snacks_terminal_opts)
end, { desc = "Toggle OpenCode terminal" })

vim.keymap.set("n", "goo", function()
	return require("opencode").operator() .. "_"
end, { desc = "Mention line to OpenCode", expr = true })
vim.keymap.set({ "n", "x" }, "go", function()
	return require("opencode").operator()
end, { desc = "Mention motion/range to OpenCode", expr = true })
vim.keymap.set("n", "<leader>om", function()
	local path = vim.api.nvim_buf_get_name(0)
	if path ~= "" then
		require("opencode").mention(path)
	end
end, { desc = "Mention current file to OpenCode" })

-- Reveal the TUI when a turn starts; notify when it finishes.
vim.api.nvim_create_autocmd("User", {
	pattern = "OpencodeEvent:session.execution.started",
	callback = function()
		local win = require("snacks.terminal").get(opencode_cmd, { create = false })
		if win then
			win:show()
		end
	end,
	desc = "Show OpenCode terminal on execution start",
})
vim.api.nvim_create_autocmd("User", {
	pattern = "OpencodeEvent:session.execution.succeeded",
	callback = function()
		vim.notify("OpenCode finished", vim.log.levels.INFO, { title = "OpenCode" })
	end,
	desc = "Notify on OpenCode execution success",
})
