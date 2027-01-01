vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "sniprun" and (kind == "install" or kind == "update") then
			vim.system({ "sh", "install.sh" }, { cwd = ev.data.path })
		end
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.F.if_nil = vim.nonnil

vim.pack.add({
	"https://www.github.com/echasnovski/mini.nvim",
	{
		src = "https://github.com/nvim-treesitter/nvim-treesitter",
		version = "main",
	},
	-- Language Server Protocols
	"https://www.github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/creativenull/efmls-configs-nvim",
	{
		src = "https://github.com/saghen/blink.cmp",
		version = vim.version.range("1.*"),
	},
	"https://github.com/mrcjkb/rustaceanvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/mfussenegger/nvim-dap",
	{
		src = "https://github.com/igorlfs/nvim-dap-view",
		version = vim.version.range("1.*"),
	},
	"https://github.com/jay-babu/mason-nvim-dap.nvim",
	"https://github.com/nvim-neotest/neotest",
	"https://github.com/nvim-neotest/nvim-nio",
	"https://github.com/nvim-neotest/neotest-python",
	"https://github.com/fredrikaverpil/neotest-golang",
	"https://github.com/marilari88/neotest-vitest",
	"https://github.com/nvim-neotest/neotest-jest",
	"https://github.com/NickvanDyke/opencode.nvim",
	{
		src = "https://github.com/MunifTanjim/nui.nvim",
	},
	{
		src = "https://github.com/m4xshen/hardtime.nvim",
		version = vim.version.range("1.*"),
	},
	"https://github.com/folke/trouble.nvim",
	"https://github.com/nvim-lua/plenary.nvim",
	{
		src = "https://github.com/ThePrimeagen/harpoon",
		version = "harpoon2",
	},
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/sindrets/diffview.nvim",
	"https://github.com/CoreyKaylor/diffbandit.nvim",
	"https://github.com/NeogitOrg/neogit",
	"https://github.com/nvim-orgmode/orgmode",
	"https://github.com/michaelb/sniprun",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/thiru/tabnv.nvim",
	"https://github.com/rafamadriz/friendly-snippets",
	"https://github.com/MagicDuck/grug-far.nvim",
	{
		src = "https://github.com/jake-stewart/multicursor.nvim",
		version = "1.0",
	},
	"https://github.com/stevearc/overseer.nvim",
	"https://github.com/folke/todo-comments.nvim",
})

local Snacks = require("snacks")

local setup_treesitter = function()
	local treesitter = require("nvim-treesitter")
	treesitter.setup({})
	local ensure_installed = {
		"vim",
		"vimdoc",
		"rust",
		"c",
		"cpp",
		"go",
		"html",
		"css",
		"javascript",
		"json",
		"lua",
		"markdown",
		"python",
		"typescript",
		"vue",
		"svelte",
		"bash",
	}

	local config = require("nvim-treesitter.config")

	local already_installed = config.get_installed()
	local parsers_to_install = {}

	for _, parser in ipairs(ensure_installed) do
		if not vim.tbl_contains(already_installed, parser) then
			table.insert(parsers_to_install, parser)
		end
	end

	if #parsers_to_install > 0 then
		treesitter.install(parsers_to_install)
	end

	local group = vim.api.nvim_create_augroup("TreeSitterConfig", { clear = true })
	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		callback = function(args)
			if vim.list_contains(config.get_installed(), vim.treesitter.language.get_lang(args.match)) then
				vim.treesitter.start(args.buf)
			end
		end,
	})
end

setup_treesitter()

require("mini.ai").setup({})
require("mini.comment").setup({})
require("mini.move").setup({})
require("mini.surround").setup({})
-- mini.cursorword removed: snacks.words (below) highlights LSP references instead.
-- mini.indentscope removed: snacks.indent + snacks.scope (below) draw the scope and provide ii/ai.
-- Don't pair next to word characters (opening before a word, closing quote after one)
local skip_next = "[^%w%%%'%[%\"%.%`%$]"
require("mini.pairs").setup({
	mappings = {
		["("] = { action = "open", pair = "()", neigh_pattern = "[^\\]" .. skip_next },
		["["] = { action = "open", pair = "[]", neigh_pattern = "[^\\]" .. skip_next },
		["{"] = { action = "open", pair = "{}", neigh_pattern = "[^\\]" .. skip_next },
		['"'] = { action = "closeopen", pair = '""', neigh_pattern = "[^\\%w]" .. skip_next, register = { cr = false } },
		["'"] = { action = "closeopen", pair = "''", neigh_pattern = "[^\\%w]" .. skip_next, register = { cr = false } },
		["`"] = { action = "closeopen", pair = "``", neigh_pattern = "[^\\%w]" .. skip_next, register = { cr = false } },
	},
})
require("mini.trailspace").setup({})
vim.keymap.set("n", "<leader>tw", require("mini.trailspace").trim, { desc = "Trim trailing whitespace" })
-- mini.bufremove removed: Snacks.bufdelete does the same (delete keeping window layout).
vim.keymap.set("n", "<leader>bd", function()
	Snacks.bufdelete.delete()
end, { desc = "Delete buffer (keep window)" })
vim.keymap.set("n", "<leader>bD", function()
	Snacks.bufdelete.delete({ force = true })
end, { desc = "Force delete buffer (keep window)" })
require("mini.splitjoin").setup({})
require("mini.align").setup({})
require("mini.cmdline").setup({})
-- mini.input removed: snacks.input (below) is the better vim.ui.input.
require("mini.jump2d").setup({})
require("mini.jump").setup({})
require("mini.bracketed").setup({
	comment = { suffix = "k" },
	indent = { suffix = "" },
})
require("mini.operators").setup({
	exchange = { prefix = "gX" },
	replace = { prefix = "gR" },
})
-- TODO/FIXME/NOTE/HACK highlighting removed here: todo-comments.nvim (below) owns those;
-- mini.hipatterns only adds hex colors now.
local hipatterns = require("mini.hipatterns")
hipatterns.setup({
	highlighters = {
		hex_color = hipatterns.gen_highlighter.hex_color(),
	},
})
require("mini.sessions").setup({})
vim.keymap.set("n", "<leader>Sw", function()
	local current = vim.v.this_session ~= "" and vim.v.this_session or vim.fn.getcwd()
	vim.ui.input({ prompt = "Session name: ", default = vim.fs.basename(current) }, function(name)
		if name and name ~= "" then
			require("mini.sessions").write(name)
		end
	end)
end, { desc = "Write session" })
vim.keymap.set("n", "<leader>Sr", function()
	require("mini.sessions").select("read")
end, { desc = "Read session" })
vim.keymap.set("n", "<leader>Sd", function()
	require("mini.sessions").select("delete")
end, { desc = "Delete session" })
-- mini.notify removed: snacks.notifier (below) replaces vim.notify.
-- mini.snippets: engine only; friendly-snippets (vim.pack above) supplies the content.
-- blink.cmp consumes this via preset = "mini_snippets" (see lsp.lua).
do
	local gen_loader = require("mini.snippets").gen_loader
	require("mini.snippets").setup({
		snippets = {
			gen_loader.from_runtime("snippets/global.json"),
			-- friendly-snippets ships per-language dirs + frameworks/, not flat {lang}.json only.
			gen_loader.from_lang({
				lang_patterns = {
					javascript = { "**/javascript.json", "**/jsdoc.json", "**/tsdoc.json" },
					typescript = { "javascript/typescript.json" },
					javascriptreact = {
						"javascript/react.json",
						"javascript/next.json",
						"javascript/react-native.json",
					},
					typescriptreact = {
						"javascript/react-ts.json",
						"javascript/next-ts.json",
						"javascript/react-native-ts.json",
					},
					vue = { "frameworks/vue/**/*.json", "**/vue.json" },
				},
			}),
			gen_loader.from_file("~/.config/nvim/snippets/global.json"),
		},
	})
end
require("mini.visits").setup({})
require("mini.icons").setup({})
require("mini.icons").mock_nvim_web_devicons()

-- Picker cwd: git toplevel when inside a repo, else cwd. Picker-only; never changes 'autochdir'.
local function picker_root()
	local out = vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })
	if vim.v.shell_error == 0 and out[1] and out[1] ~= "" then
		return out[1]
	end
	return vim.fn.getcwd()
end

local starter = require("mini.starter")
local logo = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
]]
local logo_width = 50

local function starter_action(key, icon, label, action)
	return { name = key, icon = icon, label = label, action = action, section = "" }
end

local function starter_recent_files()
	local items = {}
	-- Prefer mini.visits frecency for this project; fall back to oldfiles.
	local candidates = require("mini.visits").list_paths()
	if #candidates == 0 then
		candidates = vim.v.oldfiles
	end
	for _, path in ipairs(candidates) do
		if #items == 5 then
			break
		end
		if vim.fn.filereadable(path) == 1 then
			local dir = vim.fn.fnamemodify(path, ":~:h") .. "/"
			local label = vim.fs.basename(path)
			if vim.fn.strdisplaywidth(dir .. label) > logo_width - 6 then
				dir = vim.fn.pathshorten(dir)
			end
			local icon, icon_hl = require("mini.icons").get("file", path)
			table.insert(items, {
				name = tostring(#items + 1),
				icon = icon,
				icon_hl = icon_hl,
				dir = dir,
				label = label,
				action = function()
					vim.cmd.edit(vim.fn.fnameescape(path))
				end,
				section = "\u{f017}  Recent files",
			})
		end
	end
	return items
end

local function starter_sessions()
	local sessions = vim.tbl_values(require("mini.sessions").detected)
	table.sort(sessions, function(a, b)
		return a.modify_time > b.modify_time
	end)
	local items = {}
	for i, session in ipairs(vim.list_slice(sessions, 1, 4)) do
		table.insert(items, {
			name = tostring(i + 5),
			icon = "\u{f0c7}",
			label = session.name,
			action = function()
				require("mini.sessions").read(session.name)
			end,
			section = "\u{f07b}  Sessions",
		})
	end
	return items
end

local function starter_layout(content)
	local lines = {}
	for _, line in ipairs(content) do
		local unit = line[1]
		local item = unit and unit.type == "item" and unit.item
		if item then
			local icon, dir = item.icon .. "  ", item.dir or ""
			local gap = logo_width - vim.fn.strdisplaywidth(icon .. dir .. item.label .. item.name)
			table.insert(lines, {
				{
					type = "item_bullet",
					string = icon,
					hl = item.icon_hl or "Function",
					_item = item,
					_place_cursor = true,
				},
				{ type = "label", string = dir, hl = "Comment" },
				{ type = "label", string = item.label, hl = "MiniStarterItem" },
				{ type = "empty", string = (" "):rep(math.max(gap, 2)) },
				unit,
			})
			if item.section == "" then
				table.insert(lines, { { type = "empty", string = "" } })
			end
		else
			table.insert(lines, line)
		end
	end
	return lines
end

starter.setup({
	evaluate_single = true,
	header = logo,
	items = {
		starter_action("f", "\u{f002}", "Find file", function()
			Snacks.picker.files({ cwd = picker_root() })
		end),
		starter_action("g", "\u{f0b0}", "Grep", function()
			Snacks.picker.grep({ cwd = picker_root() })
		end),
		starter_action("e", "\u{f07c}", "Explore", function()
			Snacks.explorer({ cwd = picker_root() })
		end),
		starter_action("n", "\u{e725}", "Neogit", "Neogit"),
		starter_action("b", "\u{f15b}", "Blank buffer", "enew"),
		starter_action("q", "\u{f011}", "Quit", "qall"),
		starter_recent_files,
		starter_sessions,
	},
	content_hooks = {
		starter_layout,
		starter.gen_hook.aligning("center", "center"),
	},
	footer = "",
})

require("mini.diff").setup({
	view = {
		style = "sign",
		signs = { add = "▎", change = "▎", delete = "▎" },
	},
})

-- mini.git removed: Snacks.git.blame_line shows the commit for the cursor line (<leader>hb below).

local MiniDiff = require("mini.diff")
vim.keymap.set("n", "]h", function()
	MiniDiff.goto_hunk("next")
end, { desc = "Next git hunk" })
vim.keymap.set("n", "[h", function()
	MiniDiff.goto_hunk("prev")
end, { desc = "Prev git hunk" })
vim.keymap.set("n", "<leader>hs", MiniDiff.operator, { desc = "Stage hunk" })
vim.keymap.set("n", "<leader>hp", function()
	MiniDiff.toggle_overlay()
end, { desc = "Preview diff overlay" })
vim.keymap.set("n", "<leader>hb", function()
	Snacks.git.blame_line()
end, { desc = "Git blame/show" })

local miniclue = require("mini.clue")
miniclue.setup({
	triggers = {
		{ mode = { "n", "x" }, keys = "<Leader>" },
		{ mode = { "n", "x" }, keys = "[" },
		{ mode = { "n", "x" }, keys = "]" },
	},
	clues = {
		{ mode = "n", keys = "<Leader>b", desc = "+Buffers" },
		{ mode = "n", keys = "<Leader>B", desc = "+Debug" },
		{ mode = "n", keys = "<Leader>c", desc = "+Code" },
		{ mode = "n", keys = "<Leader>f", desc = "+Find" },
		{ mode = "n", keys = "<Leader>g", desc = "+Git/LSP" },
		{ mode = "n", keys = "<Leader>h", desc = "+Hunks" },
		{ mode = "n", keys = "<Leader>m", desc = "+MultiCursor" },
		{ mode = "n", keys = "<Leader>o", desc = "+OpenCode/Tasks" },
		{ mode = "n", keys = "<Leader>r", desc = "+Replace/Rename" },
		{ mode = "n", keys = "<Leader>s", desc = "+Splits" },
		{ mode = "n", keys = "<Leader>S", desc = "+Sessions" },
		{ mode = "n", keys = "<Leader>t", desc = "+Test" },
		{ mode = "n", keys = "<Leader>u", desc = "+Toggles" },
		{ mode = "n", keys = "<Leader>x", desc = "+Diagnostics" },
		miniclue.gen_clues.square_brackets(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		miniclue.gen_clues.z(),
	},
	window = {
		delay = 300,
		config = { width = "auto", border = "rounded" },
	},
})

require("mason").setup({})

require("mason-tool-installer").setup({
	ensure_installed = {
		-- LSP servers
		"basedpyright",
		"bash-language-server",
		"typescript-language-server",
		"clangd",
		"html-lsp",
		"css-lsp",
		"json-lsp",
		"vue-language-server",
		"svelte-language-server",
		"emmet-language-server",
		"yaml-language-server",
		"taplo",
		"marksman",

		-- linters/formatters used by the efm config below
		"luacheck",
		"stylua",
		"flake8",
		"black",
		"prettierd",
		"eslint_d",
		"fixjson",
		"shellcheck",
		"shfmt",
		"cpplint",
		"clang-format",
		"revive",
		"gofumpt",
	},
})

require("snacks").setup({
	bigfile = { enabled = true },
	-- replace_netrw=false: mini.files (below) stays the default explorer for directory buffers;
	-- snacks.explorer is used only from the <leader>e keybind.
	explorer = { enabled = true, replace_netrw = false },
	notifier = { enabled = true },
	input = { enabled = true },
	indent = {
		enabled = true,
		indent = { enabled = false },
		scope = { enabled = true, char = "╎" },
	},
	-- ii/ai scope textobjects (same keys as mini.indentscope had); jump keys stay with mini.bracketed.
	scope = { enabled = true, keys = { jump = { ["[i"] = false, ["]i"] = false } } },
	-- Only terminals with the kitty graphics protocol can render images
	-- (kitty/wezterm/ghostty); in Neovide and alacritty the picker then falls
	-- back to a binary placeholder, not an error.
	image = {
		enabled = vim.env.KITTY_WINDOW_ID ~= nil or vim.env.WEZTERM_PANE ~= nil or vim.env.GHOSTTY_RESOURCES_DIR ~= nil,
	},
	picker = {
		enabled = true,
		ui_select = false,
		actions = require("trouble.sources.snacks").actions,
		matcher = { frecency = true, history_bonus = true },
		formatters = {
			file = { filename_first = true, truncate = "left", min_width = 40 },
		},
		sources = {
			files = { layout = { preset = "vertical" } },
			grep = { layout = { preset = "vertical" } },
			grep_word = { layout = { preset = "vertical" } },
			explorer = {
				layout = { preset = "sidebar", preview = true, layout = { width = 50 } },
				actions = {
					grug_far = function(picker)
						local item = picker:current()
						if not item then
							return
						end
						local prefills = { paths = vim.fs.dirname(item.file) }
						local grug_far = require("grug-far")
						if not grug_far.has_instance("explorer") then
							grug_far.open({
								instanceName = "explorer",
								prefills = prefills,
								staticTitle = "Find and Replace from Explorer",
							})
						else
							grug_far.get_instance("explorer"):open()
							grug_far.get_instance("explorer"):update_input_values(prefills, false)
						end
					end,
				},
				win = { list = { keys = { gs = "grug_far" } } },
			},
		},
		win = {
			input = { keys = { ["<C-t>"] = { "trouble_open", mode = { "i", "n" } } } },
			list = { keys = { ["<C-t>"] = "trouble_open" } },
		},
	},
	zen = { enabled = true },
	gitbrowse = { enabled = true },
	terminal = { enabled = true },
	rename = { enabled = true },
	toggle = { enabled = true },
	scratch = { enabled = true },
	words = { enabled = true },
	statuscolumn = { enabled = true },
})
-- SnacksPickerDir defaults to NonText (#504945 on retrobox); Comment (#928374) is readable.
vim.api.nvim_set_hl(0, "SnacksPickerDir", { link = "Comment" })
vim.keymap.set("n", "<leader>go", function()
	Snacks.gitbrowse.open()
end, { desc = "Open in browser (gitbrowse)" })
vim.keymap.set("n", "<leader>.", function()
	Snacks.scratch()
end, { desc = "Toggle scratch buffer" })
vim.keymap.set("n", "]r", function()
	Snacks.words.jump(1)
end, { desc = "Next LSP reference" })
vim.keymap.set("n", "[r", function()
	Snacks.words.jump(-1)
end, { desc = "Previous LSP reference" })
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.option("spell"):map("<leader>us")
Snacks.toggle.option("wrap"):map("<leader>uw")
Snacks.toggle.option("relativenumber"):map("<leader>un")
vim.keymap.set("n", "<leader>tt", function()
	Snacks.terminal.toggle()
end, { desc = "Toggle terminal" })
vim.keymap.set("n", "<leader>z", function()
	Snacks.zen()
end, { desc = "Toggle zen mode (Snacks)" })
require("hardtime").setup({
	restriction_mode = "hint",
	disabled_keys = { ["<Up>"] = false, ["<Down>"] = false, ["<Left>"] = false, ["<Right>"] = false },
})
require("trouble").setup({})
vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
vim.keymap.set(
	"n",
	"<leader>xX",
	"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
	{ desc = "Buffer Diagnostics (Trouble)" }
)
vim.keymap.set("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols (Trouble)" })
vim.keymap.set(
	"n",
	"<leader>cl",
	"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
	{ desc = "LSP Definitions / references / ... (Trouble)" }
)
vim.keymap.set("n", "<leader>xL", "<cmd>Trouble loclist toggle<cr>", { desc = "Location List (Trouble)" })
vim.keymap.set("n", "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix List (Trouble)" })

-- Snacks.picker defaults already map <C-j>/<C-k> (navigate) and <C-q> (qflist) in the picker.
vim.keymap.set("n", "<leader>ff", function()
	Snacks.picker.files({ cwd = picker_root() })
end, { desc = "Find files" })
vim.keymap.set("n", "<leader>fo", function()
	Snacks.picker.recent()
end, { desc = "Recent files" })
vim.keymap.set("n", "<leader>fq", function()
	Snacks.picker.qflist()
end, { desc = "Quickfix" })
vim.keymap.set("n", "<leader>fg", function()
	Snacks.picker.grep({ cwd = picker_root() })
end, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", function()
	Snacks.picker.buffers()
end, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", function()
	Snacks.picker.help()
end, { desc = "Help tags" })
vim.keymap.set("n", "<leader>fH", function()
	Snacks.picker.highlights()
end, { desc = "Highlights" })
vim.keymap.set("n", "<leader>fm", function()
	Snacks.picker.man()
end, { desc = "Man pages" })
vim.keymap.set("n", "<leader>fc", function()
	Snacks.picker.grep({ cwd = picker_root(), search = vim.fn.expand("%:t:r") })
end, { desc = "Find current file" })
-- <leader>fs is buffer-local LSP symbols once an LSP attaches (lsp.lua); keep grep_word on <leader>fS.
vim.keymap.set("n", "<leader>fS", function()
	Snacks.picker.grep_word({ cwd = picker_root() })
end, { desc = "Find current string" })
vim.keymap.set("n", "<leader>fx", function()
	Snacks.picker.diagnostics_buffer()
end, { desc = "Document diagnostics" })
vim.keymap.set("n", "<leader>fX", function()
	Snacks.picker.diagnostics()
end, { desc = "Workspace diagnostics" })
vim.keymap.set("n", "<leader>fu", function()
	Snacks.picker.undo()
end, { desc = "Undo tree" })
vim.keymap.set("n", "<leader>fj", function()
	Snacks.picker.jumps()
end, { desc = "Jumps" })
vim.keymap.set("n", "<leader>fR", function()
	Snacks.picker.registers()
end, { desc = "Registers" })
vim.keymap.set("n", "<leader>fK", function()
	Snacks.picker.keymaps()
end, { desc = "Keymaps" })
vim.keymap.set("n", "<leader>fa", function()
	Snacks.picker.autocmds()
end, { desc = "Autocmds" })
vim.keymap.set("n", "<leader>fC", function()
	Snacks.picker.command_history()
end, { desc = "Command history" })
vim.keymap.set("n", "<leader>fl", function()
	Snacks.picker.lines()
end, { desc = "Lines in buffer" })
vim.keymap.set("n", "<leader>fp", function()
	Snacks.picker.projects()
end, { desc = "Projects" })
vim.keymap.set("n", "<leader>fT", function()
	Snacks.picker.todo_comments()
end, { desc = "TODO comments" })
vim.keymap.set("n", "<leader>fv", function()
	local items = {}
	for _, path in ipairs(require("mini.visits").list_paths()) do
		table.insert(items, { text = path, file = path })
	end
	Snacks.picker.pick({ title = "Visited paths", items = items, format = "file" })
end, { desc = "Visited paths (frecency)" })
vim.keymap.set("n", "<leader>fL", function()
	require("mini.visits").select_label()
end, { desc = "Visited labels" })
vim.keymap.set("n", "<leader>gs", function()
	Snacks.picker.git_status()
end, { desc = "Git status" })
vim.keymap.set("n", "<leader>gl", function()
	Snacks.picker.git_log()
end, { desc = "Git log" })
vim.keymap.set("n", "<leader>gb", function()
	Snacks.picker.git_branches()
end, { desc = "Git branches" })

require("diffview").setup({})
require("diffbandit").setup({
	ui = {
		theme = {
			background = "#282828",
			colors = {
				add = "#4f533a",
				delete = "#623c39",
				change = "#5d4e36",
				change_emphasis = "#706046",
				move = "#4a3b3f",
				move_emphasis = "#75535c",
			},
			highlights = {
				DiffBanditMoveBadge = { fg = "#d3869b", bg = "#4a3b3f", italic = true },
				DiffBanditConnectorMoveLine = { fg = "#d3869b" },
			},
		},
	},
})
vim.keymap.set("n", "<leader>gv", "<cmd>DiffBandit git<cr>", { desc = "DiffBandit" })
require("neogit").setup({})
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Neogit" })

require("orgmode").setup({
	org_agenda_files = "~/org/**/*",
	org_default_notes_file = "~/org/refile.org",
})

require("sniprun").setup({})

-- mini.files: dotfiles hidden by default (like oil was), toggle with g. inside the explorer.
local minifiles_show_dotfiles = false
local minifiles_filter_hide = function(fs_entry)
	return not vim.startswith(fs_entry.name, ".")
end
local minifiles_filter_show = function(_)
	return true
end
require("mini.files").setup({
	content = { filter = minifiles_filter_hide },
	options = { use_as_default_explorer = true },
	windows = { preview = true, width_focus = 50, width_nofocus = 15, width_preview = 60 },
	mappings = { go_in_plus = "<CR>" },
})
vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesBufferCreate",
	callback = function(args)
		local buf_id = args.data.buf_id
		vim.keymap.set("n", "g.", function()
			minifiles_show_dotfiles = not minifiles_show_dotfiles
			MiniFiles.refresh({
				content = {
					filter = minifiles_show_dotfiles and minifiles_filter_show or minifiles_filter_hide,
				},
			})
		end, { buffer = buf_id, desc = "Toggle dotfiles" })
		local map_split = function(lhs, direction)
			vim.keymap.set("n", lhs, function()
				local cur_target = MiniFiles.get_explorer_state().target_window
				local new_target = vim.api.nvim_win_call(cur_target, function()
					vim.cmd(direction .. " split")
					return vim.api.nvim_get_current_win()
				end)
				MiniFiles.set_target_window(new_target)
			end, { buffer = buf_id, desc = "Open in " .. direction })
		end
		map_split("<C-s>", "belowright horizontal")
		map_split("<C-v>", "belowright vertical")
		map_split("<C-t>", "tab")
		vim.keymap.set("n", "gs", function()
			local cur_entry_path = MiniFiles.get_fs_entry().path
			local prefills = { paths = vim.fs.dirname(cur_entry_path) }
			local grug_far = require("grug-far")
			if not grug_far.has_instance("explorer") then
				grug_far.open({
					instanceName = "explorer",
					prefills = prefills,
					staticTitle = "Find and Replace from Explorer",
				})
			else
				grug_far.get_instance("explorer"):open()
				grug_far.get_instance("explorer"):update_input_values(prefills, false)
			end
		end, { buffer = buf_id, desc = "Search and replace in directory (grug-far)" })
	end,
})
-- LSP-integrated rename: mini.files renames update imports/references via willRenameFiles.
vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesActionRename",
	callback = function(event)
		Snacks.rename.on_rename_file(event.data.from, event.data.to)
	end,
})
local function minifiles_target()
	local name = vim.api.nvim_buf_get_name(0)
	if vim.bo.buftype == "" and name ~= "" then
		return name
	end
	return vim.fn.getcwd()
end
vim.keymap.set("n", "-", function()
	MiniFiles.open(minifiles_target())
end, { desc = "Open parent directory (mini.files)" })

-- <leader>e is different from '-': snacks.explorer, which
-- hides dotfiles by default, toggles with H, and opens splits with
-- <C-s>/<C-v>/<C-t>. mini.files above remains the default explorer.
local function explorer_target()
	local name = vim.api.nvim_buf_get_name(0)
	if vim.bo.buftype == "" and name ~= "" then
		return vim.fs.dirname(name)
	end
	return vim.fn.getcwd()
end
local function toggle_snacks_explorer()
	local existing = Snacks.picker.get({ source = "explorer" })[1]
	if existing then
		existing:close()
	else
		Snacks.explorer({ cwd = explorer_target() })
	end
end
vim.keymap.set("n", "<leader>e", toggle_snacks_explorer, { desc = "Toggle file explorer (snacks.explorer)" })

require("tabnv").setup({})
vim.keymap.set("n", "<leader><leader>n", "<cmd>tabnew<cr>", { desc = "New buffer (tab)" })

local harpoon = require("harpoon")
harpoon:setup()

vim.keymap.set("n", "<leader>a", function()
	harpoon:list():add()
end, { desc = "Harpoon: add file" })

vim.keymap.set("n", "<C-h>", function()
	harpoon:list():select(1)
end, { desc = "Harpoon: select file 1" })
vim.keymap.set("n", "<C-t>", function()
	harpoon:list():select(2)
end, { desc = "Harpoon: select file 2" })
vim.keymap.set("n", "<C-n>", function()
	harpoon:list():select(3)
end, { desc = "Harpoon: select file 3" })
vim.keymap.set("n", "<C-s>", function()
	harpoon:list():select(4)
end, { desc = "Harpoon: select file 4" })

vim.keymap.set("n", "<C-S-P>", function()
	harpoon:list():prev()
end, { desc = "Harpoon: previous file" })
vim.keymap.set("n", "<C-S-N>", function()
	harpoon:list():next()
end, { desc = "Harpoon: next file" })

local function harpoon_snacks(harpoon_files)
	local items = {}
	for _, item in ipairs(harpoon_files.items) do
		table.insert(items, { text = item.value, file = item.value })
	end
	Snacks.picker.pick({ title = "Harpoon", items = items, format = "file" })
end

vim.keymap.set("n", "<C-e>", function()
	harpoon_snacks(harpoon:list())
end, { desc = "Harpoon: open picker" })

-- Project-wide find & replace (ripgrep engine; rg must be on PATH).
require("grug-far").setup({})
vim.keymap.set({ "n", "x" }, "<leader>rw", function()
	require("grug-far").open({
		prefills = { search = vim.fn.expand("<cword>") },
		visualSelectionUsage = "auto-detect",
	})
end, { desc = "Replace word under cursor (grug-far)" })
vim.keymap.set({ "n", "x" }, "<leader>rs", function()
	require("grug-far").open({ visualSelectionUsage = "auto-detect" })
end, { desc = "Replace selection (grug-far)" })
vim.keymap.set("n", "<leader>rf", function()
	require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
end, { desc = "Replace in current file (grug-far)" })

-- Multiple cursors. Leader-based on purpose: <C-n>/<C-s> etc. are harpoon above.
do
	local mc = require("multicursor-nvim")
	mc.setup()
	local set = vim.keymap.set
	set({ "n", "x" }, "<leader>mn", function()
		mc.matchAddCursor(1)
	end, { desc = "MultiCursor: add next match" })
	set({ "n", "x" }, "<leader>mN", function()
		mc.matchAddCursor(-1)
	end, { desc = "MultiCursor: add previous match" })
	set({ "n", "x" }, "<leader>ms", function()
		mc.matchSkipCursor(1)
	end, { desc = "MultiCursor: skip next match" })
	set({ "n", "x" }, "<leader>mS", function()
		mc.matchSkipCursor(-1)
	end, { desc = "MultiCursor: skip previous match" })
	set({ "n", "x" }, "<leader>ma", function()
		mc.matchAllAddCursors()
	end, { desc = "MultiCursor: add all matches" })
	set({ "n", "x" }, "<leader>mj", function()
		mc.lineAddCursor(1)
	end, { desc = "MultiCursor: add cursor below" })
	set({ "n", "x" }, "<leader>mk", function()
		mc.lineAddCursor(-1)
	end, { desc = "MultiCursor: add cursor above" })
	set({ "n", "x" }, "<leader>mJ", function()
		mc.lineSkipCursor(1)
	end, { desc = "MultiCursor: skip line below" })
	set({ "n", "x" }, "<leader>mK", function()
		mc.lineSkipCursor(-1)
	end, { desc = "MultiCursor: skip line above" })
	set({ "n", "x" }, "<leader>mi", mc.operator, { desc = "MultiCursor: operator (e.g. miwap)" })
	set("n", "<C-leftmouse>", mc.handleMouse)
	set("n", "<C-leftdrag>", mc.handleMouseDrag)
	set("n", "<C-leftrelease>", mc.handleMouseRelease)
	mc.addKeymapLayer(function(layerSet)
		layerSet({ "n", "x" }, "<left>", mc.prevCursor)
		layerSet({ "n", "x" }, "<right>", mc.nextCursor)
		layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor)
		layerSet("n", "<esc>", function()
			if not mc.cursorsEnabled() then
				mc.enableCursors()
			else
				mc.clearCursors()
			end
		end)
	end)
	vim.api.nvim_set_hl(0, "MultiCursorCursor", { reverse = true })
	vim.api.nvim_set_hl(0, "MultiCursorVisual", { link = "Visual" })
	vim.api.nvim_set_hl(0, "MultiCursorSign", { link = "SignColumn" })
	vim.api.nvim_set_hl(0, "MultiCursorMatchPreview", { link = "Search" })
	vim.api.nvim_set_hl(0, "MultiCursorDisabledCursor", { reverse = true })
	vim.api.nvim_set_hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
	vim.api.nvim_set_hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
end

-- Task runner: templates for make/cargo/go/npm/etc. Strategy defaults to terminal.
require("overseer").setup({})
vim.keymap.set("n", "<leader>oo", "<cmd>OverseerToggle<cr>", { desc = "Tasks: toggle overseer" })
vim.keymap.set("n", "<leader>or", "<cmd>OverseerRun<cr>", { desc = "Tasks: run template" })
vim.keymap.set("n", "<leader>ob", function()
	require("overseer").run_task({ tags = { require("overseer").TAG.BUILD } })
end, { desc = "Tasks: build" })
vim.keymap.set("n", "<leader>oq", "<cmd>OverseerQuickAction<cr>", { desc = "Tasks: quick action" })

-- TODO/FIXME highlighting + listing (todo-comments owns keywords; hipatterns above only does hex colors).
require("todo-comments").setup({})
vim.keymap.set("n", "<leader>xt", "<cmd>Trouble todo toggle<cr>", { desc = "TODO comments (Trouble)" })
vim.keymap.set("n", "]T", function()
	require("todo-comments").jump_next()
end, { desc = "Next TODO comment" })
vim.keymap.set("n", "[T", function()
	require("todo-comments").jump_prev()
end, { desc = "Previous TODO comment" })
