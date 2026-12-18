return {
	-- ══════════════════════════════════════════════════════════════════════
	--  DRESSING — input / select popups
	-- ══════════════════════════════════════════════════════════════════════
	{
		"stevearc/dressing.nvim",
		event = "VeryLazy",
		opts = function()
			return {
				input = {
					enabled = true,
					default_prompt = "  ",
					title_pos = "center",
					border = "rounded",
					relative = "cursor",
					prefer_width = 50,
					max_width = { 140, 0.9 },
					min_width = { 20, 0.2 },
					win_options = {
						winblend = 0,
					},
					mappings = {
						n = { ["<Esc>"] = "Close", ["<CR>"] = "Confirm" },
						i = {
							["<C-c>"] = "Close",
							["<CR>"] = "Confirm",
							["<Up>"] = "HistoryPrev",
							["<Down>"] = "HistoryNext",
						},
					},
				},
				select = {
					enabled = true,
					backend = { "telescope", "builtin" },
					builtin = {
						border = "rounded",
						relative = "editor",
						win_options = {
							winblend = 0,
						},
					},
					telescope = require("telescope.themes").get_dropdown({
						borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
						layout_config = { width = 0.55, height = 0.45 },
					}),
				},
			}
		end,
	},

	-- ══════════════════════════════════════════════════════════════════════
	--  NVIM-CMP — completion
	-- ══════════════════════════════════════════════════════════════════════
	{
		"hrsh7th/nvim-cmp",
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = {
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip",
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"hrsh7th/cmp-cmdline",
			"windwp/nvim-autopairs",
		},
		config = function()
			local cmp = require("cmp")
			local types = require("cmp.types")
			local luasnip = require("luasnip")

			-- ── Snippets ──────────────────────────────────────────────────
			local ls = require("luasnip")
			local _s = ls.snippet
			local t = ls.text_node
			local i = ls.insert_node
			local f = ls.function_node
			local c = ls.choice_node
			local fmt = require("luasnip.extras.fmt").fmt
			local rep = require("luasnip.extras").rep

			-- Python
			ls.add_snippets("python", {
				_s("main", fmt('if __name__ == "__main__":\n    {}', { i(0) })),
				_s(
					"dc",
					fmt(
						"from dataclasses import dataclass\n@dataclass\nclass {}:\n    {}: {}\n    {}",
						{ i(1, "ClassName"), i(2, "field"), i(3, "str"), i(0) }
					)
				),
				_s(
					"class",
					fmt(
						'class {}:\n    "{}"\n    def __init__(self{}):\n        {}\n        {}',
						{ i(1, "ClassName"), i(2, "Class description"), i(3), i(4), i(0) }
					)
				),
				_s(
					"def",
					fmt(
						'def {}({}):\n    "{}\n    Args:\n        {}\n    Returns:\n        {}\n    "\n    {}',
						{ i(1, "function_name"), i(2), i(3, "Description"), i(4), i(5), i(0) }
					)
				),
				_s(
					"adef",
					fmt('async def {}({}):\n    "{}"\n    {}', { i(1, "async_func"), i(2), i(3, "Description"), i(0) })
				),
				_s("try", fmt("try:\n    {}\nexcept {} as e:\n    {}", { i(1), i(2, "Exception"), i(0) })),
				_s("with", fmt("with {}({}) as {}:\n    {}", { i(1, "open"), i(2, '"file.txt"'), i(3, "f"), i(0) })),
				_s("lc", fmt("[{} for {} in {}]", { i(1, "x"), i(2, "x"), i(3, "items") })),
				_s(
					"prop",
					fmt(
						'@property\ndef {}(self):\n    "{}"\n    return self._{}\n@{}.setter\ndef {}(self, value):\n    self._{} = value',
						{ i(1, "name"), i(2, "Description"), rep(1), rep(1), rep(1), rep(1) }
					)
				),
				_s(
					"route",
					fmt('@app.{}("{}")\nasync def {}({}):\n    "{}"\n    {}', {
						c(1, { t("get"), t("post"), t("put"), t("delete") }),
						i(2, "/endpoint"),
						i(3, "handler"),
						i(4),
						i(5, "Description"),
						i(0),
					})
				),
				_s(
					"fixture",
					fmt(
						'@pytest.fixture\ndef {}():\n    "{}"\n    {}\n    yield {}\n    {}',
						{ i(1, "fixture_name"), i(2, "Description"), i(3), i(4), i(0) }
					)
				),
				_s(
					"tdef",
					fmt(
						'def {}({}) -> {}:\n    "{}"\n    {}',
						{ i(1, "func"), i(2), i(3, "None"), i(4, "Description"), i(0) }
					)
				),
				_s(
					"log",
					fmt(
						"import logging\nlogger = logging.getLogger(__name__)\nlogger.setLevel(logging.{})",
						{ c(1, { t("INFO"), t("DEBUG"), t("WARNING"), t("ERROR") }) }
					)
				),
			})

			-- Go
			ls.add_snippets("go", {
				_s("main", fmt("func main() {{\n\t{}\n}}", { i(0) })),
				_s("fn", fmt("func {}({}) {} {{\n\t{}\n}}", { i(1, "name"), i(2), i(3, "error"), i(0) })),
				_s(
					"meth",
					fmt(
						"func ({} *{}) {}({}) {} {{\n\t{}\n}}",
						{ i(1, "s"), i(2, "Struct"), i(3, "Method"), i(4), i(5, "error"), i(0) }
					)
				),
				_s(
					"iface",
					fmt("type {} interface {{\n\t{}({}) {}\n}}", { i(1, "Interface"), i(2, "Method"), i(3), i(4) })
				),
				_s("struct", fmt("type {} struct {{\n\t{} {}\n}}", { i(1, "Struct"), i(2, "Field"), i(3, "string") })),
				_s(
					"iferr",
					fmt("if err != nil {{\n\t{}\n}}", {
						c(1, {
							fmt("return {}", { i(1, "err") }),
							t("log.Fatal(err)"),
							t("return nil, err"),
							t("panic(err)"),
						}),
					})
				),
				_s(
					"handler",
					fmt("func {}(w http.ResponseWriter, r *http.Request) {{\n\t{}\n}}", { i(1, "handler"), i(0) })
				),
				_s("go", fmt("go func() {{\n\t{}\n}}()", { i(0) })),
				_s(
					"sel",
					fmt(
						"select {{\ncase {}<-{}:\n\t{}\ncase <-time.After({}):\n\t{}\n}}",
						{ i(1, "v"), i(2, "ch"), i(3), i(4, "time.Second"), i(0) }
					)
				),
				_s("forr", fmt("for {}, {} := range {} {{\n\t{}\n}}", { i(1, "i"), i(2, "v"), i(3, "slice"), i(0) })),
				_s(
					"test",
					fmt(
						'func Test{}(t *testing.T) {{\n\ttests := []struct {{\n\t\tname string\n\t\t{}\n\t}}{{\n\t\t{{\n\t\t\tname: "{}",\n\t\t\t{},\n\t\t}},\n\t}}\n\tfor _, tt := range tests {{\n\t\tt.Run(tt.name, func(t *testing.T) {{\n\t\t\t{}\n\t\t}})\n\t}}\n}}',
						{ i(1, "Function"), i(2), i(3, "test case"), i(4), i(0) }
					)
				),
				_s(
					"defer",
					fmt(
						"defer func() {{\n\tif err := {}; err != nil {{\n\t\t{}\n\t}}\n}}()",
						{ i(1, "cleanup()"), i(0) }
					)
				),
				_s(
					"ctx",
					fmt(
						"ctx, cancel := context.WithTimeout(context.Background(), {})\ndefer cancel()",
						{ i(1, "5*time.Second") }
					)
				),
			})

			-- Elixir
			ls.add_snippets("elixir", {
				_s("defm", fmt("defmodule {} do\n  @moduledoc \"\"\"\n  {}\n  \"\"\"\n\n  {}\nend", { i(1, "Module"), i(2, "Docs"), i(0) })),
				_s("def", fmt("def {}({}) do\n  {}\nend", { i(1, "name"), i(2), i(0) })),
				_s("defp", fmt("defp {}({}) do\n  {}\nend", { i(1, "name"), i(2), i(0) })),
				_s("fn", fmt("fn {} -> {} end", { i(1, "x"), i(0) })),
				_s("case", fmt("case {} do\n  {} ->\n    {}\n\n  _ ->\n    {}\nend", { i(1, "value"), i(2, "pattern"), i(3), i(0) })),
				_s("cond", fmt("cond do\n  {} ->\n    {}\n\n  true ->\n    {}\nend", { i(1, "cond"), i(2), i(0) })),
				_s("with", fmt("with {} <- {} do\n  {}\nelse\n  {} ->\n    {}\nend", { i(1, "{:ok, x}"), i(2, "expr"), i(3), i(4, "_err"), i(0) })),
				_s("pipe", fmt("{}\n|> {}", { i(1, "value"), i(0) })),
				_s("ioi", fmt('IO.inspect({}, label: "{}")', { i(1, "value"), i(2, "dbg") })),
				_s("test", fmt('test "{}" do\n  {}\nend', { i(1, "description"), i(0) })),
				_s("desc", fmt('describe "{}" do\n  {}\nend', { i(1, "description"), i(0) })),
				_s("ok", fmt("{{:ok, {}}}", { i(0, "result") })),
				_s("err", fmt("{{:error, {}}}", { i(0, "reason") })),
				_s("gs", fmt("defmodule {} do\n  use GenServer\n\n  def start_link(init_arg) do\n    GenServer.start_link(__MODULE__, init_arg, name: __MODULE__)\n  end\n\n  @impl true\n  def init(state) do\n    {{:ok, state}}\n  end\n\n  @impl true\n  def handle_call({}, _from, state) do\n    {{:reply, {}, state}}\n  end\n\n  @impl true\n  def handle_cast({}, state) do\n    {{:noreply, state}}\n  end\nend", { i(1, "MyServer"), i(2, ":get"), i(3, "state"), i(4, ":msg") })),
			})
			-- also apply to heex/eelixir where useful
			ls.add_snippets("heex", ls.get_snippets("elixir") or {})
			ls.add_snippets("eelixir", ls.get_snippets("elixir") or {})

			-- C / C++
			ls.add_snippets("c", {
				_s("main", fmt("int main(int argc, char *argv[]) {{\n    {}\n    return 0;\n}}", { i(0) })),
				_s("fn", fmt("{} {}({}) {{\n    {}\n}}", { i(1, "void"), i(2, "func"), i(3), i(0) })),
				_s("sfn", fmt("static {} {}({}) {{\n    {}\n}}", { i(1, "void"), i(2, "func"), i(3), i(0) })),
				_s("struct", fmt("typedef struct {{\n    {};\n}} {};", { i(1, "int field;"), i(2, "Name") })),
				_s("guard", fmt("#ifndef {}_H\n#define {}_H\n\n{}\n\n#endif", { rep(1), rep(1), i(0) })),
				_s("for", fmt("for (int {} = 0; {} < {}; ++{}) {{\n    {}\n}}", { i(1, "i"), rep(1), i(2, "n"), rep(1), i(0) })),
				_s("while", fmt("while ({}) {{\n    {}\n}}", { i(1, "cond"), i(0) })),
				_s("switch", fmt("switch ({}) {{\ncase {}:\n    {}\n    break;\ndefault:\n    break;\n}}", { i(1, "x"), i(2, "0"), i(0) })),
				_s("printf", fmt('printf("{}\\n"{});', { i(1, "%s"), i(0) })),
				_s("malloc", fmt("{} *{} = malloc(sizeof({}) * {});\nif (!{}) {{\n    {}\n}}", { i(1, "T"), i(2, "p"), rep(1), i(3, "n"), rep(2), i(0, "return NULL;") })),
			})
			ls.add_snippets("cpp", {
				_s("main", fmt("int main() {{\n    {}\n    return 0;\n}}", { i(0) })),
				_s("class", fmt("class {} {{\npublic:\n    {}({});\n    ~{}();\n\nprivate:\n    {};\n}};", { i(1, "Name"), rep(1), i(2), rep(1), i(0) })),
				_s("cout", fmt('std::cout << {} << "\\n";', { i(0) })),
				_s("fori", fmt("for (int {} = 0; {} < {}; ++{}) {{\n    {}\n}}", { i(1, "i"), rep(1), i(2, "n"), rep(1), i(0) })),
				_s("fore", fmt("for (const auto& {} : {}) {{\n    {}\n}}", { i(1, "x"), i(2, "range"), i(0) })),
				_s("try", fmt("try {{\n    {}\n}} catch (const std::exception& e) {{\n    {}\n}}", { i(1), i(0) })),
			})

			-- ── Autopairs ─────────────────────────────────────────────────
			require("nvim-autopairs").setup({
				check_ts = true,
				ts_config = {
					lua = { "string", "source" },
					javascript = { "string", "template_string" },
				},
				fast_wrap = {
					map = "<M-e>",
					chars = { "{", "[", "(", '"', "'" },
					pattern = [=[[%'%"%>%]%)%}%,]]=],
					end_key = "$",
					keys = "qwertyuiopzxcvbnmasdfghjkl",
					check_comma = true,
					highlight = "Search",
					highlight_grey = "Comment",
				},
			})

			local function set_cmp_hl()
				-- Follow the active onedark style instead of hardcoding a theme.
				local p = require("palette").get()
				local sel = { bg = p.bg_blue, fg = p.bg0, bold = true }
				vim.api.nvim_set_hl(0, "PmenuSel", sel)
				vim.api.nvim_set_hl(0, "CmpSel", sel)
				vim.api.nvim_set_hl(0, "Pmenu", { bg = p.bg1, fg = p.fg })
				vim.api.nvim_set_hl(0, "CmpPmenu", { bg = p.bg1, fg = p.fg })
				vim.api.nvim_set_hl(0, "CmpPmenuBorder", { fg = p.bg3, bg = p.bg1 })
				vim.api.nvim_set_hl(0, "CmpSelBorder", { fg = p.bg_blue, bg = p.bg1 })
				vim.api.nvim_set_hl(0, "CmpBorder", { fg = p.bg3, bg = p.bg1 })
				vim.api.nvim_set_hl(0, "CmpDoc", { bg = p.bg1, fg = p.fg })
				vim.api.nvim_set_hl(0, "CmpDocBorder", { fg = p.bg3, bg = p.bg1 })
				vim.api.nvim_set_hl(0, "CmpItemAbbr", { fg = p.fg, bg = "NONE" })
				vim.api.nvim_set_hl(0, "CmpItemAbbrMatch", { fg = p.cyan, bold = true, bg = "NONE" })
				vim.api.nvim_set_hl(0, "CmpItemAbbrMatchFuzzy", { fg = p.cyan, bold = true, bg = "NONE" })
				vim.api.nvim_set_hl(0, "CmpItemMenu", { fg = p.light_grey, bg = "NONE" })
				vim.api.nvim_set_hl(0, "CmpItemAbbrDeprecated", { fg = p.light_grey, strikethrough = true, bg = "NONE" })
				-- Selected-row variants.
				local sel_fg = { fg = p.bg0, bold = true, bg = "NONE" }
				local sel_match = { fg = p.bg0, bold = true, bg = "NONE" }
				vim.api.nvim_set_hl(0, "CmpItemAbbrSelected", sel_fg)
				vim.api.nvim_set_hl(0, "CmpItemAbbrMatchSelected", sel_match)
				vim.api.nvim_set_hl(0, "CmpItemAbbrMatchFuzzySelected", sel_match)
				vim.api.nvim_set_hl(0, "CmpItemMenuSelected", { fg = p.bg0, bg = "NONE" })
				vim.api.nvim_set_hl(0, "CmpItemKindSelected", sel_fg)

				-- Mirrors onedark's own LSP kind colours.
				local kind_colors = {
					Array = p.yellow,
					Boolean = p.orange,
					Class = p.yellow,
					Color = p.green,
					Constant = p.orange,
					Constructor = p.blue,
					Enum = p.purple,
					EnumMember = p.yellow,
					Event = p.yellow,
					Field = p.purple,
					File = p.blue,
					Folder = p.orange,
					Function = p.blue,
					Interface = p.green,
					Key = p.cyan,
					Keyword = p.cyan,
					Method = p.blue,
					Module = p.orange,
					Namespace = p.red,
					Null = p.grey,
					Number = p.orange,
					Object = p.red,
					Operator = p.red,
					Package = p.yellow,
					Property = p.cyan,
					Reference = p.orange,
					Snippet = p.red,
					String = p.green,
					Struct = p.purple,
					Text = p.light_grey,
					TypeParameter = p.red,
					Unit = p.green,
					Value = p.orange,
					Variable = p.purple,
				}
				for kind, color in pairs(kind_colors) do
					vim.api.nvim_set_hl(0, "CmpItemKind" .. kind, { fg = color, bg = "NONE" })
					vim.api.nvim_set_hl(0, "CmpItemKind" .. kind .. "Selected", { fg = p.bg0, bold = true, bg = "NONE" })
				end
			end
			set_cmp_hl()
			vim.api.nvim_create_autocmd("ColorScheme", { pattern = "*", callback = set_cmp_hl })
			-- Re-apply after startup; some plugins/themes reset highlights late.
			vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", callback = set_cmp_hl })
			vim.defer_fn(set_cmp_hl, 100)

			-- ── CMP setup ─────────────────────────────────────────────────
			local function is_big_buffer(bufnr)
				local ok, name = pcall(vim.api.nvim_buf_get_name, bufnr)
				if not ok or name == "" then
					return false
				end
				local ok_stat, stat = pcall(vim.uv.fs_stat, name)
				return ok_stat and stat and stat.size and stat.size > 200 * 1024
			end

			cmp.setup({
				enabled = function()
					if vim.api.nvim_get_mode().mode == "c" then
						return true
					end
					local bufnr = vim.api.nvim_get_current_buf()
					if vim.bo[bufnr].buftype == "prompt" then
						return false
					end
					if is_big_buffer(bufnr) then
						return false
					end
					return true
				end,
				performance = {
					debounce = 80,
					throttle = 40,
					fetching_timeout = 150,
					max_view_entries = 30,
					async_budget = 1,
				},
				-- Don't auto-resolve docs while scrolling completion items; this is a common cause of lag.
				view = { docs = { auto_open = false } },
				completion = { completeopt = "menu,menuone,noselect" },
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},
				window = {
					completion = {
						border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
						scrollbar = true,
						col_offset = -3,
						side_padding = 1,
						winhighlight = "Normal:CmpPmenu,FloatBorder:CmpPmenuBorder,CursorLine:CmpSel,Search:None,PmenuSel:CmpSel",
						win_options = { winblend = 0 },
					},
					documentation = {
						border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
						max_width = 72,
						max_height = 14,
						scrollbar = true,
						winhighlight = "Normal:CmpDoc,FloatBorder:CmpDocBorder",
						win_options = { winblend = 0 },
					},
				},
				formatting = {
					fields = { "kind", "abbr", "menu" },
					format = function(entry, item)
						local menu = {
							nvim_lsp = "lsp",
							luasnip = "snip",
							buffer = "buf",
							path = "path",
							cmdline = "cmd",
						}
						item.menu = menu[entry.source.name] or entry.source.name
						local abbr = item.abbr or ""
						if #abbr > 44 then
							item.abbr = abbr:sub(1, 43) .. "…"
						end
						return item
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<C-n>"] = cmp.mapping.select_next_item(),
					["<C-p>"] = cmp.mapping.select_prev_item(),
					["<C-b>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-e>"] = cmp.mapping.abort(),
					["<C-y>"] = cmp.mapping.confirm({ select = true }),
					-- Manually open docs only when needed, to avoid scroll lag.
					["<C-g>"] = function()
						if cmp.visible_docs() then
							cmp.close_docs()
						else
							cmp.open_docs()
						end
					end,
				}),
				sources = cmp.config.sources({
					{
						name = "nvim_lsp",
						priority = 1000,
						max_item_count = 25,
						entry_filter = function(entry)
							return require("cmp.types").lsp.CompletionItemKind[entry:get_kind()] ~= "Text"
						end,
					},
					{ name = "luasnip", priority = 750, max_item_count = 15 },
					{ name = "path", priority = 250, max_item_count = 15 },
				}, {
					{
						name = "buffer",
						priority = 200,
						keyword_length = 4,
						max_item_count = 10,
						option = {
							-- Avoid indexing huge/hidden buffers; this is a common cause of lag.
							get_bufnrs = function()
								local bufs = {}
								for _, buf in ipairs(vim.api.nvim_list_bufs()) do
									if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == "" then
										local name = vim.api.nvim_buf_get_name(buf)
										local ok, stat = pcall(vim.uv.fs_stat, name)
										if not ok or not stat or (stat.size or 0) < 200 * 1024 then
											table.insert(bufs, buf)
										end
									end
								end
								return bufs
							end,
							indexing_interval = 200,
							indexing_batch_size = 200,
							max_indexed_line_length = 1024,
						},
					},
				}),
				experimental = {
					ghost_text = false,
				},
			})

			-- ── Cmdline completion (/, :, :search) ─────────────────────────
			cmp.setup.cmdline("/", {
				mapping = cmp.mapping.preset.cmdline(),
				sources = cmp.config.sources({ { name = "buffer" } }),
			})
			cmp.setup.cmdline(":", {
				mapping = cmp.mapping.preset.cmdline(),
				sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
			})

			local cmp_autopairs = require("nvim-autopairs.completion.cmp")
			cmp.event:on("confirm_done", function(event)
				local item = event.entry:get_completion_item()
				local k = item and item.kind
				if k == types.lsp.CompletionItemKind.Function or k == types.lsp.CompletionItemKind.Method then
					cmp_autopairs.on_confirm_done()(event)
					vim.schedule(function()
						if vim.api.nvim_get_mode().mode:match("[is]") then
							cmp.complete({ reason = cmp.ContextReason.Auto })
						end
					end)
				end
			end)
		end,
	},

	-- ══════════════════════════════════════════════════════════════════════
	--  LSP CORE
	-- ══════════════════════════════════════════════════════════════════════
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile", "VeryLazy" },
		dependencies = {
			{ "williamboman/mason.nvim", cmd = { "Mason", "MasonInstall", "MasonUpdate" } },
			"williamboman/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			{
				"j-hui/fidget.nvim",
				enabled = false,
				opts = { notification = { window = { winblend = 0 } } },
			},
			"hrsh7th/cmp-nvim-lsp",
			"nvim-telescope/telescope.nvim",
		},
		config = function()
			-- ── Diagnostic config ─────────────────────────────────────────
			vim.diagnostic.config({
				virtual_text = {
					prefix = "●",
					spacing = 4,
					severity = { min = vim.diagnostic.severity.HINT },
					format = function(d)
						local msg = d.message:gsub("%s+", " ")
						if #msg > 120 then
							msg = msg:sub(1, 119) .. "…"
						end
						return msg
					end,
				},
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = " ",
						[vim.diagnostic.severity.WARN] = " ",
						[vim.diagnostic.severity.HINT] = " ",
						[vim.diagnostic.severity.INFO] = " ",
					},
				},
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				float = {
					border = "rounded",
					source = "if_many",
					header = "",
					prefix = function(d)
						local icons = { ERROR = " ", WARN = " ", INFO = " ", HINT = " " }
						local level = vim.diagnostic.severity[d.severity]
						return icons[level] .. " ", "Diagnostic" .. level:gsub("^%l", string.upper)
					end,
					focusable = true,
					style = "minimal",
					max_width = 100,
					max_height = 30,
				},
			})

			-- ── Hover handler ─────────────────────────────────────────────
			require("lspconfig.ui.windows").default_options.border = "rounded"
			vim.lsp.handlers["textDocument/hover"] = function(err, result, ctx, config)
				return vim.lsp.handlers.hover(
					err,
					result,
					ctx,
					vim.tbl_deep_extend("force", config or {}, {
						border = "rounded",
						max_width = 100,
						max_height = 30,
						title = "  󰋼 Documentation ",
					})
				)
			end
			-- ── Signature handler ─────────────────────────────────────────
			vim.lsp.handlers["textDocument/signatureHelp"] = function(err, result, ctx, config)
				return vim.lsp.handlers.signature_help(
					err,
					result,
					ctx,
					vim.tbl_deep_extend("force", config or {}, {
						border = "rounded",
						focusable = false,
						relative = "cursor",
						title = "  󰊕 Signature ",
					})
				)
			end
			-- ── LspAttach ─────────────────────────────────────────────────
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
				callback = function(event)
					local map = function(keys, func, desc)
						vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
					end
					local tb = require("telescope.builtin")

					map("gd", tb.lsp_definitions, "[G]oto [D]efinition")
					map("gr", tb.lsp_references, "[G]oto [R]eferences")
					map("gI", tb.lsp_implementations, "[G]oto [I]mplementation")
					map("<leader>D", tb.lsp_type_definitions, "Type [D]efinition")
					map("<leader>ds", tb.lsp_document_symbols, "[D]ocument [S]ymbols")
					map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
					map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
					map("K", vim.lsp.buf.hover, "Hover Documentation")
					map("<leader>hr", vim.lsp.buf.hover, "Hover Documentation")
					map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
					map("<leader>q", function()
						tb.diagnostics({ bufnr = 0 })
					end, "Buffer Diagnostics")
					map("<leader>Q", tb.diagnostics, "Workspace Diagnostics")
					map("]d", vim.diagnostic.goto_next, "Next [D]iagnostic")
					map("[d", vim.diagnostic.goto_prev, "Previous [D]iagnostic")

					map("<leader>df", vim.diagnostic.open_float, "Diagnostic Float")
					map("<leader>cl", vim.lsp.codelens.run, "[C]ode [L]ens run")
					map("<leader>oi", function()
						vim.lsp.buf.code_action({
							context = { only = { "source.organizeImports" }, diagnostics = {} },
							apply = true,
						})
					end, "Organize Imports")

					local client = vim.lsp.get_clients({ id = event.data.client_id })[1]
					if client then
						if client.server_capabilities.inlayHintProvider and client.name ~= "ruff" then
							vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
						end
						if client.server_capabilities.codeLensProvider then
							vim.lsp.codelens.enable(true, { bufnr = event.buf })
						end
						if client.server_capabilities.documentHighlightProvider then
							local augrp = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
							vim.api.nvim_create_autocmd(
								{ "CursorHold", "CursorHoldI" },
								{ buffer = event.buf, group = augrp, callback = vim.lsp.buf.document_highlight }
							)
							vim.api.nvim_create_autocmd(
								{ "CursorMoved", "CursorMovedI" },
								{ buffer = event.buf, group = augrp, callback = vim.lsp.buf.clear_references }
							)
						end
					end
				end,
			})

			-- ── Capabilities ──────────────────────────────────────────────
			local capabilities = vim.tbl_deep_extend(
				"force",
				vim.lsp.protocol.make_client_capabilities(),
				require("cmp_nvim_lsp").default_capabilities()
			)

			-- ── Servers ───────────────────────────────────────────────────
			local servers = {
				clangd = {
					cmd = {
						"clangd",
						"--background-index",
						"--clang-tidy",
						"--header-insertion=iwyu",
						"--completion-style=detailed",
						"--function-arg-placeholders",
						"--fallback-style=llvm",
						"--offset-encoding=utf-16",
					},
					init_options = {
						usePlaceholders = true,
						completeUnimported = true,
						clangdFileStatus = true,
					},
					capabilities = { offsetEncoding = { "utf-16" } },
					filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
				},
				bashls = {
					filetypes = { "bash", "sh", "zsh" },
					settings = {
						bashIde = { highlightParsingErrors = true, addSemicolons = true },
					},
				},
				gopls = {
					settings = {
						gopls = {
							gofumpt = true,
							usePlaceholders = true,
							completeUnimported = true,
							staticcheck = true,
							analyses = {
								nilness = true,
								unusedparams = true,
								unusedwrite = true,
								useany = true,
							},
							hints = {
								assignVariableTypes = true,
								compositeLiteralFields = true,
								compositeLiteralTypes = true,
								constantValues = true,
								functionTypeParameters = true,
								parameterNames = true,
								rangeVariableTypes = true,
							},
						},
					},
				},
				elixirls = {
					cmd = { "elixir-ls" },
					filetypes = { "elixir", "eelixir", "heex", "surface" },
					settings = {
						elixirLS = {
							dialyzerEnabled = false,
							fetchDeps = false,
							enableTestLenses = false,
							suggestSpecs = false,
						},
					},
				},
				pyright = {
					settings = {
						python = {
							analysis = {
								autoSearchPaths = true,
								diagnosticMode = "openFilesOnly",
								useLibraryCodeForTypes = true,
								typeCheckingMode = "basic",
							},
						},
					},
				},
				ruff = {
					filetypes = { "python" },
					on_attach = function(client, bufnr)
						-- Ruff handles linting/code actions; Pyright handles types/hover.
						client.server_capabilities.hoverProvider = false
					end,
				},
				lua_ls = {
					settings = {
						Lua = {
							runtime = { version = "LuaJIT" },
							workspace = {
								checkThirdParty = false,
								library = { "${3rd}/luv/library", unpack(vim.api.nvim_get_runtime_file("", true)) },
							},
							completion = { callSnippet = "Replace" },
							telemetry = { enable = false },
							diagnostics = { globals = { "vim" } },
						},
					},
				},
			}

			-- ── Mason ─────────────────────────────────────────────────────
			require("mason").setup({
				ui = {
					border = "rounded",
					width = 0.8,
					height = 0.8,
					icons = {
						package_installed = "󰄬 ",
						package_pending = "󰔟 ",
						package_uninstalled = "󰅖 ",
					},
				},
			})

			local ensure_installed = vim.tbl_keys(servers)
			ensure_installed = vim.tbl_filter(function(s)
				-- bashls is often installed system-wide via npm; don't force Mason for it.
				return s ~= "bashls"
			end, ensure_installed)
			local mason_name = {
				elixirls = "elixir-ls",
				lua_ls = "lua-language-server",
			}
			ensure_installed = vim.tbl_map(function(s)
				return mason_name[s] or s
			end, ensure_installed)
			-- Also ensure formatters (best-effort). shfmt is nice for shell/pentest scripts.
			vim.list_extend(ensure_installed, { "stylua", "gofumpt", "goimports", "ruff", "clang-format", "shfmt" })
			require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

			require("mason-lspconfig").setup({ automatic_enable = false })
			for server_name, server_opts in pairs(servers) do
				local starts = true
				local cmd = server_opts.cmd
				if type(cmd) == "table" and #cmd > 0 then
					starts = vim.fn.executable(cmd[1]) == 1
				end
				if not starts then
					vim.notify(server_name .. ": binary not found, LSP disabled", vim.log.levels.WARN)
				else
					local opts = vim.tbl_deep_extend("force", {}, server_opts)
					opts.capabilities = vim.tbl_deep_extend("force", {}, capabilities, opts.capabilities or {})
					vim.lsp.config(server_name, opts)
					vim.lsp.enable(server_name)
				end
			end
		end,
	},
}
