-- OpenCode integration (opencode.nvim v2 branch):
-- The plugin auto-discovers the OpenCode background service (service.json
-- registration) and registers this Neovim as an IDE for the TUI. The TUI
-- itself runs in a snacks.terminal toggle inside Neovim.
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
