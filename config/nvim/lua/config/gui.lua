if not vim.g.neovide then
	return
end

local data = vim.fn.expand("~/.local/share")
vim.env.CARGO_HOME = data .. "/cargo"
vim.env.RUSTUP_HOME = data .. "/rustup"
vim.env.GOROOT = "/usr/local/go"
vim.env.GOPATH = data .. "/go"
vim.env.NPM_CONFIG_USERCONFIG = vim.fn.expand("~/.config/npm/npmrc")
vim.env.PATH = table.concat({
	data .. "/mise/shims",
	vim.fn.expand("~/.local/bin"),
	vim.env.PATH,
	data .. "/go/bin",
	"/usr/local/go/bin",
	data .. "/cargo/bin",
	data .. "/npm/bin",
}, ":")

vim.o.title = true
vim.g.neovide_opacity = 0.85
vim.g.neovide_normal_opacity = 0.85
vim.g.neovide_padding_top = 12
vim.g.neovide_padding_bottom = 12
vim.g.neovide_padding_left = 12
vim.g.neovide_padding_right = 12
vim.g.neovide_hide_mouse_when_typing = true
vim.g.neovide_cursor_animation_length = 0
vim.g.neovide_cursor_short_animation_length = 0

vim.keymap.set({ "i", "c" }, "<C-S-v>", "<C-r><C-o>+", { desc = "Paste from system clipboard" })
vim.keymap.set("x", "<C-S-c>", '"+y', { desc = "Copy to system clipboard" })

local function zoom(factor)
	return function()
		vim.g.neovide_scale_factor = (vim.g.neovide_scale_factor or 1) * factor
	end
end
vim.keymap.set("n", "<C-=>", zoom(1.1), { desc = "Zoom in" })
vim.keymap.set("n", "<C-+>", zoom(1.1), { desc = "Zoom in" })
vim.keymap.set("n", "<C-->", zoom(1 / 1.1), { desc = "Zoom out" })
