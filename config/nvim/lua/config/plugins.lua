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
	"https://github.com/folke/zen-mode.nvim",
	"https://github.com/folke/which-key.nvim",
	{
		src = "https://github.com/MunifTanjim/nui.nvim",
	},
	{
		src = "https://github.com/m4xshen/hardtime.nvim",
		version = vim.version.range("1.*"),
	},
	"https://github.com/folke/trouble.nvim",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/stevearc/oil.nvim",
	{
		src = "https://github.com/ThePrimeagen/harpoon",
		version = "harpoon2",
	},
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/sindrets/diffview.nvim",
	"https://github.com/NeogitOrg/neogit",
	"https://github.com/nvim-orgmode/orgmode",
	"https://github.com/michaelb/sniprun",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/thiru/tabnv.nvim",
})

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
require("mini.cursorword").setup({})
require("mini.indentscope").setup({})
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
require("mini.bufremove").setup({})
vim.keymap.set("n", "<leader>bd", function()
	require("mini.bufremove").delete()
end, { desc = "Delete buffer (keep window)" })
vim.keymap.set("n", "<leader>bD", function()
	require("mini.bufremove").delete(0, true)
end, { desc = "Force delete buffer (keep window)" })
require("mini.splitjoin").setup({})
require("mini.align").setup({})
require("mini.cmdline").setup({})
require("mini.input").setup({})
require("mini.jump2d").setup({})
require("mini.bracketed").setup({
	comment = { suffix = "k" },
	indent = { suffix = "" },
})
require("mini.operators").setup({
	exchange = { prefix = "gX" },
	replace = { prefix = "gR" },
})
local hipatterns = require("mini.hipatterns")
hipatterns.setup({
	highlighters = {
		fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
		hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
		todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
		note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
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
require("mini.notify").setup({})
require("mini.icons").setup({})
require("mini.icons").mock_nvim_web_devicons()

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
	for _, path in ipairs(vim.v.oldfiles) do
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
		starter_action("f", "\u{f002}", "Find file", "Telescope find_files"),
		starter_action("g", "\u{f0b0}", "Grep", "Telescope live_grep"),
		starter_action("e", "\u{f07c}", "Explore", "Oil"),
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

require("mini.git").setup({})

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
	require("mini.git").show_at_cursor()
end, { desc = "Git blame/show" })

require("mason").setup({})

require("mason-tool-installer").setup({
	ensure_installed = {
		-- LSP servers
		"pyright",
		"bash-language-server",
		"typescript-language-server",
		"clangd",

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

require("zen-mode").setup({})
require("which-key").setup({})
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

local actions = require("telescope.actions")
require("telescope").setup({
	defaults = {
		mappings = {
			i = {
				["<C-k>"] = actions.move_selection_previous,
				["<C-j>"] = actions.move_selection_next,
				["<C-q>"] = actions.smart_send_to_qflist + actions.open_qflist,
			},
		},
	},
})
local telescope_builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", telescope_builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fo", telescope_builtin.oldfiles, { desc = "Telescope Oldfiles" })
vim.keymap.set("n", "<leader>fq", telescope_builtin.quickfix, { desc = "Telescope Quickfix" })
vim.keymap.set("n", "<leader>fg", telescope_builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", telescope_builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", telescope_builtin.help_tags, { desc = "Telescope help tags" })
vim.keymap.set("n", "<leader>fm", function()
	telescope_builtin.man_pages({ sections = { "ALL" } })
end, { desc = "Telescope man pages" })
vim.keymap.set("n", "<leader>fc", function()
	telescope_builtin.grep_string({ search = vim.fn.expand("%:t:r") })
end, { desc = "Find current file" })
vim.keymap.set("n", "<leader>fs", function()
	telescope_builtin.grep_string({})
end, { desc = "Find current string" })
vim.keymap.set("n", "<leader>fx", function()
	telescope_builtin.diagnostics({ bufnr = 0 })
end, { desc = "Telescope document diagnostics" })
vim.keymap.set("n", "<leader>fX", telescope_builtin.diagnostics, { desc = "Telescope workspace diagnostics" })

require("diffview").setup({})
require("neogit").setup({})
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Neogit" })

require("orgmode").setup({
	org_agenda_files = "~/org/**/*",
	org_default_notes_file = "~/org/refile.org",
})

require("sniprun").setup({})

local oil = require("oil")
oil.setup({
	keymaps = {
		["<CR>"] = {
			callback = function()
				local entry, dir = oil.get_cursor_entry(), oil.get_current_dir()
				if not (vim.w.oil_sidebar and entry and entry.type ~= "directory" and dir) then
					return oil.select()
				end
				vim.cmd("wincmd p")
				if vim.w.oil_sidebar then
					vim.cmd("botright vsplit")
					vim.w.oil_sidebar = nil
				end
				vim.cmd.edit(vim.fn.fnameescape(dir .. entry.name))
			end,
			desc = "Open entry (sidebar: in main window)",
			mode = "n",
		},
	},
})
vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })

local function sidebar_width()
	return math.floor(vim.o.columns * 0.2)
end
vim.keymap.set("n", "<leader>e", function()
	local wins = vim.api.nvim_tabpage_list_wins(0)
	for _, win in ipairs(wins) do
		if vim.w[win].oil_sidebar then
			if win ~= vim.api.nvim_get_current_win() then
				vim.api.nvim_set_current_win(win)
			elseif #wins > 1 then
				vim.api.nvim_win_close(win, false)
			end
			return
		end
	end
	local name = vim.api.nvim_buf_get_name(0)
	local dir = oil.get_current_dir()
		or (vim.bo.buftype == "" and name ~= "" and vim.fs.dirname(name))
		or vim.fn.getcwd()
	vim.cmd("topleft vsplit")
	vim.w.oil_sidebar = true
	vim.wo.winfixwidth = true
	vim.api.nvim_win_set_width(0, sidebar_width())
	oil.open(dir)
end, { desc = "Toggle oil sidebar" })
vim.api.nvim_create_autocmd("BufWinEnter", {
	pattern = "oil://*",
	callback = function(ev)
		if vim.w.oil_sidebar then
			vim.bo[ev.buf].buflisted = false
		end
	end,
})
vim.api.nvim_create_autocmd("VimResized", {
	callback = function()
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if vim.w[win].oil_sidebar then
				vim.api.nvim_win_set_width(win, sidebar_width())
			end
		end
	end,
})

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

local function harpoon_telescope(harpoon_files)
	local conf = require("telescope.config").values
	local file_paths = {}
	for _, item in ipairs(harpoon_files.items) do
		table.insert(file_paths, item.value)
	end

	require("telescope.pickers")
		.new({}, {
			prompt_title = "Harpoon",
			finder = require("telescope.finders").new_table({
				results = file_paths,
			}),
			previewer = conf.file_previewer({}),
			sorter = conf.generic_sorter({}),
		})
		:find()
end

vim.keymap.set("n", "<C-e>", function()
	harpoon_telescope(harpoon:list())
end, { desc = "Harpoon: open Telescope window" })
