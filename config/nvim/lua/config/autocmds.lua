local augroup = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

-- Format on save (ONLY real file buffers, ONLY when efm is attached)
vim.api.nvim_create_autocmd("BufWritePre", {
	group = augroup,
	pattern = {
		"*.lua",
		"*.py",
		"*.go",
		"*.js",
		"*.jsx",
		"*.ts",
		"*.tsx",
		"*.json",
		"*.css",
		"*.scss",
		"*.html",
		"*.sh",
		"*.bash",
		"*.zsh",
		"*.c",
		"*.cpp",
		"*.h",
		"*.hpp",
		"*.rs",
		"*.vue",
		"*.svelte",
		"*.toml",
		"*.yaml",
		"*.yml",
		"*.md",
	},
	callback = function(args)
		-- avoid formatting non-file buffers (helps prevent weird write prompts)
		if vim.bo[args.buf].buftype ~= "" then
			return
		end
		if not vim.bo[args.buf].modifiable then
			return
		end
		if vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end

		-- Prefer efm (linters/formatters per language); fall back to rust-analyzer,
		-- which has no efm entry. Other servers (gopls, ts_ls, ...) keep their hands off.
		local formatter = nil
		for _, c in ipairs(vim.lsp.get_clients({ bufnr = args.buf })) do
			if c.name == "efm" then
				formatter = "efm"
				break
			elseif c.name == "rust-analyzer" then
				formatter = "rust-analyzer"
			end
		end
		if not formatter then
			return
		end

		pcall(vim.lsp.buf.format, {
			bufnr = args.buf,
			timeout_ms = 2000,
			filter = function(c)
				return c.name == formatter
			end,
		})
	end,
})

-- highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.hl.hl_op()
	end,
})

-- return to last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	desc = "Restore last cursor position",
	callback = function()
		if vim.o.diff then -- except in diff mode
			return
		end

		local last_pos = vim.api.nvim_buf_get_mark(0, '"') -- {line, col}
		local last_line = vim.api.nvim_buf_line_count(0)

		local row = last_pos[1]
		if row < 1 or row > last_line then
			return
		end

		pcall(vim.api.nvim_win_set_cursor, 0, last_pos)
	end,
})

-- Neovim's built-in terminal must match the system terminal (alacritty, Super+T;
-- see config/alacritty/alacritty.toml) palette exactly, not the colorscheme's defaults.
local function sync_terminal_colors()
	vim.g.terminal_color_background = "#282828"
	vim.g.terminal_color_foreground = "#d4be98"
	local palette = {
		"#3c3836",
		"#ea6962",
		"#a9b665",
		"#d8a657",
		"#7daea3",
		"#d3869b",
		"#89b482",
		"#d4be98",
		"#928374",
		"#ea6962",
		"#a9b665",
		"#d8a657",
		"#7daea3",
		"#d3869b",
		"#89b482",
		"#d4be98",
	}
	for i, color in ipairs(palette) do
		vim.g["terminal_color_" .. (i - 1)] = color
	end
end
vim.api.nvim_create_autocmd("ColorScheme", { group = augroup, callback = sync_terminal_colors })
sync_terminal_colors()

-- Overall palette must match the terminal (config/alacritty/alacritty.toml)
-- exactly, not retrobox's hard-gruvbox hexes: remap every retrobox/plugin
-- color to the canonical terminal palette on ColorScheme and at VimEnter
-- (once plugins have defined their own groups). Canonical targets are not
-- map keys, so re-running is idempotent.
local terminal_palette_map = {
	["#000000"] = "#3c3836",
	["#121212"] = "#282828",
	["#1c1c1c"] = "#282828",
	["#202020"] = "#282828",
	["#2f1f1a"] = "#3c3836",
	["#273923"] = "#3c3836",
	["#2a405a"] = "#3c3836",
	["#2b2b2b"] = "#3c3836",
	["#2c2c2c"] = "#3c3836",
	["#303030"] = "#3c3836",
	["#353535"] = "#3c3836",
	["#37352f"] = "#3c3836",
	["#3a4a3a"] = "#3c3836",
	["#3c3c3c"] = "#3c3836",
	["#504945"] = "#928374",
	["#7c6f64"] = "#928374",
	["#666666"] = "#928374",
	["#777777"] = "#928374",
	["#808080"] = "#928374",
	["#8b8b8b"] = "#928374",
	["#a89984"] = "#d4be98",
	["#ebdbb2"] = "#d4be98",
	["#fbf1c7"] = "#d4be98",
	["#bdae93"] = "#d4be98",
	["#d3d3d3"] = "#d4be98",
	["#fcfcfc"] = "#d4be98",
	["#ffffff"] = "#d4be98",
	["#fb5944"] = "#ea6962",
	["#cc241d"] = "#ea6962",
	["#d04a38"] = "#ea6962",
	["#602222"] = "#ea6962",
	["#881515"] = "#ea6962",
	["#ff0000"] = "#ea6962",
	["#b8bb26"] = "#a9b665",
	["#98971a"] = "#a9b665",
	["#949634"] = "#a9b665",
	["#97991f"] = "#a9b665",
	["#749d66"] = "#a9b665",
	["#769f67"] = "#a9b665",
	["#a2cb94"] = "#a9b665",
	["#96f291"] = "#a9b665",
	["#b3f6c0"] = "#a9b665",
	["#90ee90"] = "#a9b665",
	["#32cd32"] = "#a9b665",
	["#008000"] = "#a9b665",
	["#055d20"] = "#a9b665",
	["#fabd2f"] = "#d8a657",
	["#d79921"] = "#d8a657",
	["#fe8019"] = "#d8a657",
	["#d65d0e"] = "#d8a657",
	["#f79000"] = "#d8a657",
	["#ffa500"] = "#d8a657",
	["#ffec63"] = "#d8a657",
	["#ffff00"] = "#d8a657",
	["#5f431f"] = "#d8a657",
	["#83a598"] = "#7daea3",
	["#458588"] = "#7daea3",
	["#8094b4"] = "#7daea3",
	["#1e90ff"] = "#7daea3",
	["#add8e6"] = "#7daea3",
	["#689d6a"] = "#89b482",
	["#8ec07c"] = "#89b482",
	["#66eeff"] = "#89b482",
	["#00f1f5"] = "#89b482",
	["#b16286"] = "#d3869b",
	["#d484ff"] = "#d3869b",
	["#f70067"] = "#d3869b",
	["#4f2f4f"] = "#3c3836",
	["#0f4f4f"] = "#3c3836",
	-- Neogit/GrugFar hardcode their own palettes; map them onto canonical too.
	["#212121"] = "#ea6962",
	["#363636"] = "#3c3836",
	["#404040"] = "#3c3836",
	["#7e7e7e"] = "#928374",
	["#9ec298"] = "#a9b665",
	["#829233"] = "#a9b665",
	["#682525"] = "#ea6962",
	["#c25751"] = "#d8a657",
	["#72956c"] = "#d8a657",
	["#8b9553"] = "#a9b665",
	["#70946b"] = "#89b482",
	["#d1242f"] = "#ea6962",
}
-- Terminals only apply their opacity to cells without an explicit background.
local normal_bg = vim.g.neovide and "#282828" or "NONE"
local function apply_terminal_palette()
	for group, hl in pairs(vim.api.nvim_get_hl(0, {})) do
		if not hl.link then
			local changed, opts = false, {}
			for k, v in pairs(hl) do
				if k == "fg" or k == "bg" or k == "sp" then
					local mapped = terminal_palette_map[string.format("#%06x", v)]
					if mapped then
						opts[k] = mapped
						changed = true
					else
						opts[k] = v
					end
				elseif k ~= "ctermfg" and k ~= "ctermbg" and k ~= "cterm" and k ~= "default" then
					opts[k] = v
				end
			end
			local bg = type(opts.bg) == "number" and string.format("#%06x", opts.bg) or opts.bg
			if bg == "#282828" and normal_bg == "NONE" and not hl.reverse then
				opts.bg = nil
				changed = true
			end
			if changed then
				vim.api.nvim_set_hl(0, group, opts)
			end
		end
	end
	vim.api.nvim_set_hl(0, "Normal", { fg = "#d4be98", bg = normal_bg })
	vim.api.nvim_set_hl(0, "NormalNC", { fg = "#d4be98", bg = normal_bg })
	vim.api.nvim_set_hl(0, "Cursor", { fg = "#282828", bg = "#d4be98" })
	vim.api.nvim_set_hl(0, "Visual", { bg = "#3c3836" })
	vim.api.nvim_set_hl(0, "Search", { fg = "#282828", bg = "#d8a657" })
	vim.api.nvim_set_hl(0, "IncSearch", { fg = "#282828", bg = "#d8a657", bold = true })
	vim.api.nvim_set_hl(0, "DiffAdd", { fg = "#a9b665", bg = "#3c3836" })
	vim.api.nvim_set_hl(0, "DiffChange", { fg = "#d8a657", bg = "#3c3836" })
	vim.api.nvim_set_hl(0, "DiffDelete", { fg = "#ea6962", bg = "#3c3836" })
	vim.api.nvim_set_hl(0, "DiffText", { fg = "#d4be98", bg = "#3c3836", bold = true, underline = true })
end
vim.api.nvim_create_autocmd("ColorScheme", {
	group = augroup,
	pattern = "retrobox",
	callback = apply_terminal_palette,
})
vim.api.nvim_create_autocmd("VimEnter", { group = augroup, callback = apply_terminal_palette })
-- Some plugins define their highlight groups lazily on first use.
vim.api.nvim_create_autocmd("BufEnter", { group = augroup, callback = apply_terminal_palette })
apply_terminal_palette()

-- libvterm answers OSC 10/11 queries with hardcoded black/white; answer them (and OSC 4
-- palette queries) ourselves with the palette above so apps like opencode ("system"
-- theme) derive the right palette inside :terminal.
local function osc_color(hex)
	local r, g, b = hex:match("#(%x%x)(%x%x)(%x%x)")
	if not r then
		return nil
	end
	return string.format("rgb:%s%s/%s%s/%s%s", r, r, g, g, b, b)
end
vim.api.nvim_create_autocmd("TermRequest", {
	group = augroup,
	callback = function(ev)
		local job = vim.b[ev.buf].terminal_job_id
		if not job then
			return
		end
		local seq = ev.data.sequence
		local resp
		if seq:match("^\027]11;") and vim.g.terminal_color_background then
			local c = osc_color(vim.g.terminal_color_background)
			resp = c and ("\027]11;" .. c .. "\007")
		elseif seq:match("^\027]10;") and vim.g.terminal_color_foreground then
			local c = osc_color(vim.g.terminal_color_foreground)
			resp = c and ("\027]10;" .. c .. "\007")
		else
			local idx = seq:match("^\027]4;(%d+);")
			local hex = idx and vim.g["terminal_color_" .. idx]
			local c = type(hex) == "string" and osc_color(hex)
			resp = c and ("\027]4;" .. idx .. ";" .. c .. "\007")
		end
		if resp then
			vim.fn.chansend(job, resp)
		end
	end,
})

-- Terminal buffers: returning (click or window switch) resumes typing in the job
-- instead of starting a visual selection in terminal-normal mode.
vim.api.nvim_create_autocmd("TermOpen", {
	group = augroup,
	callback = function(args)
		vim.keymap.set("n", "<LeftMouse>", function()
			vim.cmd("startinsert")
		end, { buffer = args.buf, desc = "Focus terminal (resume typing)" })
	end,
})
vim.api.nvim_create_autocmd("WinEnter", {
	group = augroup,
	callback = function()
		if vim.bo.buftype == "terminal" and vim.fn.mode(1) == "nt" then
			vim.cmd("startinsert")
		end
	end,
})

-- wrap, linebreak and spellcheck on markdown and text files
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "markdown", "text", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})
