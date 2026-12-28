local Snacks = require("snacks")

local augroup = vim.api.nvim_create_augroup("UserLsp", { clear = true })

local diagnostic_signs = {
	Error = "\u{f057} ",
	Warn = "\u{f071} ",
	Hint = "\u{ea61}",
	Info = "\u{f05a}",
}

vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 4 },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = diagnostic_signs.Error,
			[vim.diagnostic.severity.WARN] = diagnostic_signs.Warn,
			[vim.diagnostic.severity.INFO] = diagnostic_signs.Info,
			[vim.diagnostic.severity.HINT] = diagnostic_signs.Hint,
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = true,
		header = "",
		prefix = "",
		focusable = false,
		style = "minimal",
	},
})

-- Diagnostic* highlights use the terminal palette (alacritty.toml) exactly.
local function set_retrobox_diagnostic_colors()
	local palette = {
		red = "#ea6962",
		orange = "#d8a657",
		blue = "#7daea3",
		aqua = "#89b482",
		green = "#a9b665",
		gray = "#928374",
	}

	vim.api.nvim_set_hl(0, "DiagnosticError", { fg = palette.red })
	vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = palette.orange })
	vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = palette.blue })
	vim.api.nvim_set_hl(0, "DiagnosticHint", { fg = palette.aqua })
	vim.api.nvim_set_hl(0, "DiagnosticOk", { fg = palette.green })

	vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { sp = palette.red, underline = true })
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", { sp = palette.orange, underline = true })
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo", { sp = palette.blue, underline = true })
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineHint", { sp = palette.aqua, underline = true })
	vim.api.nvim_set_hl(0, "LspInlayHint", { fg = palette.gray, italic = true })
end

-- Mason hardcodes its own accent palette instead of linking to theme groups;
-- re-derive it from the terminal palette so its UI blends in.
local function set_retrobox_mason_colors()
	local palette = {
		bg = "#282828",
		gray = "#928374",
		green = "#a9b665",
		orange = "#d8a657",
	}

	vim.api.nvim_set_hl(0, "MasonHeader", { bold = true, fg = palette.bg, bg = palette.orange })
	vim.api.nvim_set_hl(0, "MasonHeaderSecondary", { bold = true, fg = palette.bg, bg = palette.green })

	vim.api.nvim_set_hl(0, "MasonHighlight", { fg = palette.green })
	vim.api.nvim_set_hl(0, "MasonHighlightBlock", { bg = palette.green, fg = palette.bg })
	vim.api.nvim_set_hl(0, "MasonHighlightBlockBold", { bg = palette.green, fg = palette.bg, bold = true })

	vim.api.nvim_set_hl(0, "MasonHighlightSecondary", { fg = palette.orange })
	vim.api.nvim_set_hl(0, "MasonHighlightBlockSecondary", { bg = palette.orange, fg = palette.bg })
	vim.api.nvim_set_hl(0, "MasonHighlightBlockBoldSecondary", { bg = palette.orange, fg = palette.bg, bold = true })

	vim.api.nvim_set_hl(0, "MasonMuted", { fg = palette.gray })
	vim.api.nvim_set_hl(0, "MasonMutedBlock", { bg = palette.gray, fg = palette.bg })
	vim.api.nvim_set_hl(0, "MasonMutedBlockBold", { bg = palette.gray, fg = palette.bg, bold = true })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = augroup,
	pattern = "retrobox",
	desc = "Re-derive diagnostic and Mason colors from the terminal palette",
	callback = function()
		set_retrobox_diagnostic_colors()
		set_retrobox_mason_colors()
	end,
})

set_retrobox_diagnostic_colors()
set_retrobox_mason_colors()

do
	local orig = vim.lsp.util.open_floating_preview
	function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
		opts = opts or {}
		opts.border = opts.border or "rounded"
		return orig(contents, syntax, opts, ...)
	end
end

local function lsp_on_attach(ev)
	local client = vim.lsp.get_client_by_id(ev.data.client_id)
	if not client then
		return
	end

	local bufnr = ev.buf
	local opts = { noremap = true, silent = true, buffer = bufnr }

	local function map(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
	end

	map("<leader>gd", function()
		Snacks.picker.lsp_definitions()
	end, "LSP definitions")

	map("<leader>gD", vim.lsp.buf.declaration, "Go to declaration")

	map("<leader>gS", function()
		vim.cmd("vsplit")
		vim.lsp.buf.definition()
	end, "Go to definition in vertical split")

	map("<leader>ca", vim.lsp.buf.code_action, "Code action")
	map("<leader>cc", vim.lsp.codelens.run, "Run code lens")
	map("<leader>cf", function()
		vim.lsp.buf.format({ bufnr = bufnr })
	end, "Format buffer")
	map("<leader>gi", function()
		Snacks.picker.lsp_incoming_calls()
	end, "LSP incoming calls")
	map("<leader>gO", function()
		Snacks.picker.lsp_outgoing_calls()
	end, "LSP outgoing calls")
	map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")

	map("<leader>D", function()
		vim.diagnostic.open_float({ scope = "line" })
	end, "Show line diagnostics (float)")
	map("<leader>d", function()
		vim.diagnostic.open_float({ scope = "cursor" })
	end, "Show diagnostic under cursor (float)")
	map("<leader>nd", function()
		vim.diagnostic.jump({ count = 1 })
	end, "Next diagnostic")

	map("<leader>pd", function()
		vim.diagnostic.jump({ count = -1 })
	end, "Previous diagnostic")

	map("K", vim.lsp.buf.hover, "Hover documentation")

	map("<leader>fr", function()
		Snacks.picker.lsp_references()
	end, "LSP references")
	map("<leader>ft", function()
		Snacks.picker.lsp_type_definitions()
	end, "LSP type definitions")
	map("<leader>fs", function()
		Snacks.picker.lsp_symbols()
	end, "LSP document symbols")
	map("<leader>fw", function()
		Snacks.picker.lsp_workspace_symbols()
	end, "LSP workspace symbols")
	map("<leader>fi", function()
		Snacks.picker.lsp_implementations()
	end, "LSP implementations")
	map("<leader>uh", function()
		vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
	end, "Toggle inlay hints")

	if client:supports_method("textDocument/codeAction", bufnr) then
		map("<leader>oi", function()
			vim.lsp.buf.code_action({
				context = { only = { "source.organizeImports" }, diagnostics = {} },
				apply = true,
				bufnr = bufnr,
			})
			vim.defer_fn(function()
				vim.lsp.buf.format({ bufnr = bufnr })
			end, 50)
		end, "Organize imports and format")
	end
end

vim.api.nvim_create_autocmd("LspAttach", { group = augroup, callback = lsp_on_attach })

vim.keymap.set("n", "<leader>q", function()
	vim.diagnostic.setloclist({ open = true })
end, { desc = "Open diagnostic list" })

require("blink.cmp").setup({
	keymap = {
		preset = "none",
		["<C-Space>"] = { "show", "hide" },
		["<CR>"] = { "accept", "fallback" },
		["<C-j>"] = { "select_next", "fallback" },
		["<C-k>"] = { "select_prev", "fallback" },
		["<Down>"] = { "select_next", "fallback" },
		["<Up>"] = { "select_prev", "fallback" },
		["<Tab>"] = { "snippet_forward", "fallback" },
		["<S-Tab>"] = { "snippet_backward", "fallback" },
	},
	appearance = { nerd_font_variant = "mono" },
	completion = {
		menu = {
			auto_show = function()
				return vim.bo.filetype ~= "markdown"
			end,
		},
	},
	cmdline = { enabled = false },
	signature = { enabled = true },
	snippets = { preset = "mini_snippets" },
	sources = { default = { "lsp", "path", "snippets", "buffer" } },
	fuzzy = {
		implementation = "prefer_rust",
		prebuilt_binaries = { download = true },
	},
})

vim.lsp.config["*"] = {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
}

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim", "MiniFiles" } },
			inlayHints = { enable = true },
			telemetry = { enable = false },
		},
	},
})
-- basedpyright (not stock pyright): implements inlay hints natively.
vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard",
				inlayHints = {
					variableTypes = true,
					functionReturnTypes = true,
					callArgumentNames = false,
				},
			},
		},
	},
})
vim.lsp.config("bashls", {})
local ts_inlay = {
	includeInlayParameterNames = "none",
	includeInlayFunctionParameterTypeHints = true,
	includeInlayVariableTypeHints = true,
	includeInlayPropertyDeclarationTypeHints = true,
	includeInlayFunctionLikeReturnTypeHints = true,
	includeInlayEnumMemberValueHints = true,
}
-- Vue language server runs in hybrid mode (template/CSS/HTML only); TS in .vue
-- files needs ts_ls loaded with @vue/typescript-plugin from the Mason install.
local vue_plugin_path = vim.fn.stdpath("data")
	.. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
vim.lsp.config("ts_ls", {
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
	init_options = {
		plugins = {
			{
				name = "@vue/typescript-plugin",
				location = vue_plugin_path,
				languages = { "vue" },
			},
		},
	},
	settings = {
		typescript = { inlayHints = ts_inlay },
		javascript = { inlayHints = ts_inlay },
	},
})
vim.lsp.config("gopls", {
	settings = {
		gopls = {
			staticcheck = true,
			inlayHints = {
				assignVariableTypes = true,
				compositeLiteralFields = true,
				compositeLiteralTypes = true,
				constantValues = true,
				parameterNames = false,
				rangeVariableTypes = true,
			},
		},
	},
})
vim.lsp.config("clangd", {
	filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
})
vim.lsp.config("html", {})
vim.lsp.config("cssls", {})
vim.lsp.config("jsonls", {
	settings = {
		json = { validate = { enable = true } },
	},
})
vim.lsp.config("vue_ls", {})
vim.lsp.config("svelte", {})
-- Mason's emmet-language-server package ships `emmet-language-server`, not lspconfig's default `emmet-ls`.
vim.lsp.config("emmet_ls", {
	cmd = { "emmet-language-server", "--stdio" },
	root_markers = { ".git", "package.json" },
})
vim.lsp.config("yamlls", {
	settings = {
		yaml = { schemaStore = { enable = true } },
	},
})
vim.lsp.config("taplo", {})
vim.lsp.config("marksman", {})

vim.g.rustaceanvim = {
	server = {
		capabilities = require("blink.cmp").get_lsp_capabilities(),
		settings = {
			rust = {
				inlayHints = {
					typeHints = { enable = true },
					parameterHints = { enable = false },
					chainingHints = { enable = true },
				},
			},
		},
	},
}

do
	local luacheck = require("efmls-configs.linters.luacheck")
	-- Pin the rc: luacheck on stdin otherwise only finds .luacheckrc when nvim's cwd is the config dir.
	luacheck.lintCommand = require("efmls-configs.fs").executable("luacheck")
		.. " --codes --no-color --quiet --config "
		.. vim.fn.stdpath("config")
		.. "/.luacheckrc -"
	local stylua = require("efmls-configs.formatters.stylua")

	local flake8 = require("efmls-configs.linters.flake8")
	local black = require("efmls-configs.formatters.black")

	local prettier_d = require("efmls-configs.formatters.prettier_d")
	local eslint_d = require("efmls-configs.linters.eslint_d")

	local fixjson = require("efmls-configs.formatters.fixjson")

	local shellcheck = require("efmls-configs.linters.shellcheck")
	local shfmt = require("efmls-configs.formatters.shfmt")

	local cpplint = require("efmls-configs.linters.cpplint")
	local clangfmt = require("efmls-configs.formatters.clang_format")

	local go_revive = require("efmls-configs.linters.go_revive")
	local gofumpt = require("efmls-configs.formatters.gofumpt")

	vim.lsp.config("efm", {
		filetypes = {
			"c",
			"cpp",
			"css",
			"go",
			"html",
			"javascript",
			"javascriptreact",
			"json",
			"jsonc",
			"lua",
			"markdown",
			"python",
			"sh",
			"typescript",
			"typescriptreact",
			"vue",
			"svelte",
		},
		init_options = { documentFormatting = true },
		settings = {
			languages = {
				c = { clangfmt, cpplint },
				go = { gofumpt, go_revive },
				cpp = { clangfmt, cpplint },
				css = { prettier_d },
				html = { prettier_d },
				javascript = { eslint_d, prettier_d },
				javascriptreact = { eslint_d, prettier_d },
				json = { eslint_d, fixjson },
				jsonc = { eslint_d, fixjson },
				lua = { luacheck, stylua },
				markdown = { prettier_d },
				python = { flake8, black },
				sh = { shellcheck, shfmt },
				typescript = { eslint_d, prettier_d },
				typescriptreact = { eslint_d, prettier_d },
				vue = { eslint_d, prettier_d },
				svelte = { eslint_d, prettier_d },
			},
		},
	})
end

vim.lsp.enable({
	"lua_ls",
	"basedpyright",
	"bashls",
	"ts_ls",
	"gopls",
	"clangd",
	"efm",
	"html",
	"cssls",
	"jsonls",
	"vue_ls",
	"svelte",
	"emmet_ls",
	"yamlls",
	"taplo",
	"marksman",
})

vim.lsp.inlay_hint.enable(true)
