-- Focus — a near-monochrome theme for deep work.
--
-- Design: almost everything is the same quiet foreground. Color is spent only
-- where it carries meaning, so your eye lands on structure and diagnostics,
-- not on syntax confetti. Max 4 hues (sage, sand, rose, blue) on a warm
-- charcoal canvas taken from the Alacritty focus palette.
--
-- What gets color (and why):
--   sage  — keywords/control flow + cursor/search anchor: structural signposts
--   sand  — strings & literals: the data you scan for
--   rose  — errors/deletes only: danger
--   blue  — info/hints/types lightly: calm secondary signal
-- Everything else is fg or dim gray.

local M = {}

local P = {
	-- canvas (matches alacritty focus.toml)
	bg0 = "#202221", -- main background
	bg1 = "#262928", -- floats / sidebar
	bg2 = "#2D302F", -- raised / panels / cursorline base
	bg3 = "#3A3E3B", -- borders / subtle ui
	bg4 = "#2A2D2C", -- cursorline
	sel = "#363A37", -- selection / visual

	-- text
	fg0 = "#D8DCD6", -- main code/text
	fg1 = "#B9BDB8", -- secondary text
	dim = "#777D78", -- comments / line numbers / noise
	faint = "#505552", -- very subtle (indent guides, separators)

	-- 4 hues (max)
	sage = "#A9C3A2", -- primary accent: structure / focus
	sand = "#D6C9A6", -- literals / warnings
	rose = "#D8B0B0", -- errors / danger
	blue = "#AFC4D4", -- info / hints / quiet secondary

	none = "NONE",
}

M.palette = P

local function hi(group, opts)
	local set = {}
	for _, k in ipairs({ "fg", "bg", "sp" }) do
		if opts[k] then
			set[k] = opts[k]
		end
	end
	if opts.gui then
		for _, a in ipairs(vim.split(opts.gui, ",")) do
			if a ~= "" then
				set[a] = true
			end
		end
	end
	vim.api.nvim_set_hl(0, group, set)
end

local function link(from, to)
	vim.api.nvim_set_hl(0, from, { link = to })
end

function M.apply()
	vim.o.background = "dark"
	vim.g.colors_name = "focus"
	vim.g.focus_palette = P

	-- Core UI
	hi("Normal", { fg = P.fg0, bg = P.bg0 })
	hi("NormalNC", { fg = P.fg1, bg = P.bg0 })
	hi("NormalFloat", { fg = P.fg0, bg = P.bg1 })
	hi("FloatBorder", { fg = P.bg3, bg = P.bg1 })
	hi("FloatTitle", { fg = P.sage, bg = P.bg1, gui = "bold" })
	hi("WinSeparator", { fg = P.bg3, bg = P.bg0 })
	hi("VertSplit", { fg = P.bg3, bg = P.bg0 })
	hi("EndOfBuffer", { fg = P.bg0 })
	hi("SignColumn", { fg = P.dim, bg = P.bg0 })
	hi("ColorColumn", { bg = P.bg1 })
	hi("CursorLine", { bg = P.bg4 })
	hi("CursorLineNr", { fg = P.sage, bg = P.bg4 })
	hi("CursorLineSign", { bg = P.bg4 })
	hi("CursorLineFold", { fg = P.dim, bg = P.bg4 })
	hi("LineNr", { fg = P.faint })
	hi("LineNrAbove", { fg = P.faint })
	hi("LineNrBelow", { fg = P.faint })
	hi("Folded", { fg = P.dim, bg = P.bg1 })
	hi("FoldColumn", { fg = P.dim, bg = P.bg0 })
	hi("NonText", { fg = P.faint })
	hi("SpecialKey", { fg = P.faint })
	hi("Whitespace", { fg = P.faint })
	hi("Visual", { bg = P.sel })
	hi("VisualNOS", { bg = P.sel })
	hi("Search", { fg = P.bg0, bg = P.sand })
	hi("IncSearch", { fg = P.bg0, bg = P.sage, gui = "bold" })
	hi("CurSearch", { fg = P.bg0, bg = P.sage, gui = "bold" })
	hi("Substitute", { fg = P.bg0, bg = P.rose })
	hi("MatchParen", { fg = P.sage, bg = P.bg3, gui = "bold" })
	hi("Cursor", { fg = P.bg0, bg = P.sage })
	hi("TermCursor", { fg = P.bg0, bg = P.sage })
	hi("TermCursorNC", { fg = P.bg0, bg = P.dim })

	hi("Pmenu", { fg = P.fg1, bg = P.bg2 })
	hi("PmenuSel", { fg = P.fg0, bg = P.sel, gui = "bold" })
	hi("PmenuSbar", { bg = P.bg2 })
	hi("PmenuThumb", { bg = P.dim })
	hi("PmenuKind", { fg = P.dim, bg = P.bg2 })
	hi("PmenuKindSel", { fg = P.sage, bg = P.sel })
	hi("PmenuExtra", { fg = P.dim, bg = P.bg2 })
	hi("PmenuExtraSel", { fg = P.fg1, bg = P.sel })
	hi("PmenuMatch", { fg = P.sage, gui = "bold" })
	hi("PmenuMatchSel", { fg = P.sage, gui = "bold" })

	hi("StatusLine", { fg = P.fg1, bg = P.bg1 })
	hi("StatusLineNC", { fg = P.dim, bg = P.bg1 })
	hi("TabLine", { fg = P.dim, bg = P.bg1 })
	hi("TabLineSel", { fg = P.fg0, bg = P.bg2 })
	hi("TabLineFill", { bg = P.bg1 })
	hi("WinBar", { fg = P.fg1, bg = P.bg0 })
	hi("WinBarNC", { fg = P.dim, bg = P.bg0 })

	hi("Directory", { fg = P.fg1 })
	hi("Title", { fg = P.fg0, gui = "bold" })
	hi("Question", { fg = P.fg1 })
	hi("MoreMsg", { fg = P.sage })
	hi("ModeMsg", { fg = P.fg1, gui = "bold" })
	hi("WarningMsg", { fg = P.sand })
	hi("ErrorMsg", { fg = P.rose })
	hi("WildMenu", { fg = P.bg0, bg = P.sage })

	hi("DiffAdd", { fg = P.sage, bg = P.bg1 })
	hi("DiffChange", { fg = P.sand, bg = P.bg1 })
	hi("DiffDelete", { fg = P.rose, bg = P.bg1 })
	hi("DiffText", { fg = P.bg0, bg = P.sand })
	hi("Added", { fg = P.sage })
	hi("Changed", { fg = P.sand })
	hi("Removed", { fg = P.rose })

	hi("SpellBad", { sp = P.rose, gui = "undercurl" })
	hi("SpellCap", { sp = P.blue, gui = "undercurl" })
	hi("SpellLocal", { sp = P.blue, gui = "undercurl" })
	hi("SpellRare", { sp = P.sand, gui = "undercurl" })

	-- Syntax: mostly monochrome. Color only for structure & literals.
	hi("Comment", { fg = P.dim, gui = "italic" })
	hi("SpecialComment", { fg = P.dim, gui = "italic" })

	hi("Constant", { fg = P.fg0 })
	hi("String", { fg = P.sand })
	hi("Character", { fg = P.sand })
	hi("Number", { fg = P.fg0 })
	hi("Boolean", { fg = P.fg0 })
	hi("Float", { fg = P.fg0 })

	hi("Identifier", { fg = P.fg0 })
	hi("Function", { fg = P.fg0 })

	hi("Statement", { fg = P.sage })
	hi("Conditional", { fg = P.sage })
	hi("Repeat", { fg = P.sage })
	hi("Label", { fg = P.sage })
	hi("Operator", { fg = P.fg1 })
	hi("Keyword", { fg = P.sage })
	hi("Exception", { fg = P.sage })

	hi("PreProc", { fg = P.fg1 })
	hi("Include", { fg = P.sage })
	hi("Define", { fg = P.fg1 })
	hi("Macro", { fg = P.fg1 })
	hi("PreCondit", { fg = P.fg1 })

	hi("Type", { fg = P.fg1 })
	hi("StorageClass", { fg = P.sage })
	hi("Structure", { fg = P.fg1 })
	hi("Typedef", { fg = P.fg1 })

	hi("Special", { fg = P.fg1 })
	hi("SpecialChar", { fg = P.sand })
	hi("Tag", { fg = P.fg1 })
	hi("Delimiter", { fg = P.fg1 })
	hi("Debug", { fg = P.rose })

	hi("Underlined", { fg = P.blue, gui = "underline" })
	hi("Ignore", { fg = P.dim })
	hi("Error", { fg = P.rose })
	hi("Todo", { fg = P.bg0, bg = P.sand, gui = "bold" })

	-- Diagnostics (meaningful color only here)
	hi("DiagnosticError", { fg = P.rose })
	hi("DiagnosticWarn", { fg = P.sand })
	hi("DiagnosticInfo", { fg = P.blue })
	hi("DiagnosticHint", { fg = P.dim })
	hi("DiagnosticOk", { fg = P.sage })
	hi("DiagnosticUnderlineError", { sp = P.rose, gui = "undercurl" })
	hi("DiagnosticUnderlineWarn", { sp = P.sand, gui = "undercurl" })
	hi("DiagnosticUnderlineInfo", { sp = P.blue, gui = "undercurl" })
	hi("DiagnosticUnderlineHint", { sp = P.dim, gui = "undercurl" })
	hi("DiagnosticVirtualTextError", { fg = P.rose })
	hi("DiagnosticVirtualTextWarn", { fg = P.sand })
	hi("DiagnosticVirtualTextInfo", { fg = P.blue })
	hi("DiagnosticVirtualTextHint", { fg = P.dim })
	hi("DiagnosticSignError", { fg = P.rose, bg = P.bg0 })
	hi("DiagnosticSignWarn", { fg = P.sand, bg = P.bg0 })
	hi("DiagnosticSignInfo", { fg = P.blue, bg = P.bg0 })
	hi("DiagnosticSignHint", { fg = P.dim, bg = P.bg0 })

	hi("LspReferenceText", { bg = P.bg2 })
	hi("LspReferenceRead", { bg = P.bg2 })
	hi("LspReferenceWrite", { bg = P.bg2 })
	hi("LspSignatureActiveParameter", { fg = P.sage, gui = "bold" })
	hi("LspInlayHint", { fg = P.dim, bg = P.bg1 })
	hi("LspCodeLens", { fg = P.dim })

	-- Treesitter: keep it calm. Most things -> Normal/fg.
	link("@variable", "Identifier")
	link("@variable.builtin", "Identifier")
	link("@variable.parameter", "Identifier")
	link("@variable.member", "Identifier")
	hi("@variable.parameter", { fg = P.fg0, gui = "italic" })

	link("@constant", "Constant")
	link("@constant.builtin", "Constant")
	link("@constant.macro", "Constant")
	link("@module", "Identifier")
	link("@module.builtin", "Identifier")
	link("@label", "Label")

	link("@string", "String")
	link("@string.documentation", "Comment")
	link("@string.regexp", "String")
	link("@string.escape", "SpecialChar")
	link("@string.special", "String")
	link("@string.special.symbol", "String")
	link("@string.special.url", "Underlined")

	link("@character", "Character")
	link("@character.special", "SpecialChar")
	link("@boolean", "Boolean")
	link("@number", "Number")
	link("@number.float", "Float")

	link("@type", "Type")
	link("@type.builtin", "Type")
	link("@type.definition", "Type")
	link("@type.qualifier", "Keyword")
	link("@attribute", "Identifier")
	link("@property", "Identifier")

	link("@function", "Function")
	link("@function.builtin", "Function")
	link("@function.call", "Function")
	link("@function.macro", "Function")
	link("@function.method", "Function")
	link("@function.method.call", "Function")
	link("@constructor", "Function")

	link("@operator", "Operator")
	link("@keyword", "Keyword")
	link("@keyword.coroutine", "Keyword")
	link("@keyword.function", "Keyword")
	link("@keyword.operator", "Keyword")
	link("@keyword.import", "Keyword")
	link("@keyword.type", "Keyword")
	link("@keyword.modifier", "Keyword")
	link("@keyword.repeat", "Repeat")
	link("@keyword.return", "Keyword")
	link("@keyword.debug", "Keyword")
	link("@keyword.exception", "Exception")
	link("@keyword.conditional", "Conditional")
	link("@keyword.conditional.ternary", "Conditional")

	link("@punctuation", "Delimiter")
	link("@punctuation.delimiter", "Delimiter")
	link("@punctuation.bracket", "Delimiter")
	link("@punctuation.special", "Delimiter")

	link("@comment", "Comment")
	link("@comment.documentation", "Comment")
	hi("@comment.todo", { fg = P.bg0, bg = P.sand, gui = "bold" })
	hi("@comment.note", { fg = P.bg0, bg = P.blue, gui = "bold" })
	hi("@comment.warning", { fg = P.bg0, bg = P.sand, gui = "bold" })
	hi("@comment.error", { fg = P.bg0, bg = P.rose, gui = "bold" })

	link("@markup.strong", "Bold")
	hi("@markup.strong", { fg = P.fg0, gui = "bold" })
	hi("@markup.italic", { fg = P.fg0, gui = "italic" })
	hi("@markup.strikethrough", { fg = P.dim, gui = "strikethrough" })
	hi("@markup.underline", { gui = "underline" })
	hi("@markup.heading", { fg = P.fg0, gui = "bold" })
	link("@markup.heading.1", "@markup.heading")
	link("@markup.heading.2", "@markup.heading")
	link("@markup.heading.3", "@markup.heading")
	link("@markup.heading.4", "@markup.heading")
	link("@markup.heading.5", "@markup.heading")
	link("@markup.heading.6", "@markup.heading")
	hi("@markup.quote", { fg = P.dim, gui = "italic" })
	hi("@markup.math", { fg = P.fg1 })
	link("@markup.link", "Underlined")
	hi("@markup.link.label", { fg = P.fg1 })
	hi("@markup.link.url", { fg = P.blue, gui = "underline" })
	hi("@markup.raw", { fg = P.fg1 })
	hi("@markup.list", { fg = P.fg1 })

	link("@tag", "Tag")
	link("@tag.attribute", "Identifier")
	link("@tag.delimiter", "Delimiter")
	link("@tag.builtin", "Tag")

	link("@diff.plus", "DiffAdd")
	link("@diff.minus", "DiffDelete")
	link("@diff.delta", "DiffChange")

	-- LSP semantic tokens (keep quiet)
	link("@lsp.type.class", "Type")
	link("@lsp.type.decorator", "Function")
	link("@lsp.type.enum", "Type")
	link("@lsp.type.enumMember", "Constant")
	link("@lsp.type.function", "Function")
	link("@lsp.type.interface", "Type")
	link("@lsp.type.macro", "Macro")
	link("@lsp.type.method", "Function")
	link("@lsp.type.namespace", "Identifier")
	link("@lsp.type.parameter", "@variable.parameter")
	link("@lsp.type.property", "Identifier")
	link("@lsp.type.struct", "Type")
	link("@lsp.type.type", "Type")
	link("@lsp.type.typeParameter", "Type")
	link("@lsp.type.variable", "Identifier")
	link("@lsp.type.keyword", "Keyword")
	link("@lsp.type.comment", "Comment")
	link("@lsp.type.string", "String")
	link("@lsp.type.number", "Number")
	link("@lsp.type.operator", "Operator")

	-- Git
	hi("GitSignsAdd", { fg = P.sage })
	hi("GitSignsChange", { fg = P.sand })
	hi("GitSignsDelete", { fg = P.rose })
	hi("GitSignsAddNr", { fg = P.sage })
	hi("GitSignsChangeNr", { fg = P.sand })
	hi("GitSignsDeleteNr", { fg = P.rose })
	hi("diffAdded", { fg = P.sage })
	hi("diffRemoved", { fg = P.rose })
	hi("diffChanged", { fg = P.sand })

	-- Telescope
	hi("TelescopeNormal", { fg = P.fg0, bg = P.bg1 })
	hi("TelescopeBorder", { fg = P.bg3, bg = P.bg1 })
	hi("TelescopePromptNormal", { fg = P.fg0, bg = P.bg2 })
	hi("TelescopePromptBorder", { fg = P.bg3, bg = P.bg2 })
	hi("TelescopePromptTitle", { fg = P.bg0, bg = P.sage, gui = "bold" })
	hi("TelescopePreviewTitle", { fg = P.bg0, bg = P.fg1, gui = "bold" })
	hi("TelescopeResultsTitle", { fg = P.bg0, bg = P.fg1, gui = "bold" })
	hi("TelescopeSelection", { fg = P.fg0, bg = P.sel, gui = "bold" })
	hi("TelescopeSelectionCaret", { fg = P.sage, bg = P.sel })
	hi("TelescopeMatching", { fg = P.sage, gui = "bold" })
	hi("TelescopePromptPrefix", { fg = P.sage })

	-- NvimTree
	hi("NvimTreeNormal", { fg = P.fg1, bg = P.bg0 })
	hi("NvimTreeNormalNC", { fg = P.fg1, bg = P.bg0 })
	hi("NvimTreeRootFolder", { fg = P.fg0, gui = "bold" })
	hi("NvimTreeFolderIcon", { fg = P.dim })
	hi("NvimTreeFolderName", { fg = P.fg1 })
	hi("NvimTreeOpenedFolderName", { fg = P.fg0 })
	hi("NvimTreeEmptyFolderName", { fg = P.dim })
	hi("NvimTreeIndentMarker", { fg = P.faint })
	hi("NvimTreeGitDirty", { fg = P.sand })
	hi("NvimTreeGitNew", { fg = P.sage })
	hi("NvimTreeGitDeleted", { fg = P.rose })
	hi("NvimTreeSpecialFile", { fg = P.fg0, gui = "bold" })
	hi("NvimTreeOpenedFile", { fg = P.fg0 })
	hi("NvimTreeCursorLine", { bg = P.bg2 })
	hi("NvimTreeWinSeparator", { fg = P.bg3, bg = P.bg0 })

	-- Cmp
	hi("CmpItemAbbr", { fg = P.fg1 })
	hi("CmpItemAbbrDeprecated", { fg = P.dim, gui = "strikethrough" })
	hi("CmpItemAbbrMatch", { fg = P.sage, gui = "bold" })
	hi("CmpItemAbbrMatchFuzzy", { fg = P.sage })
	hi("CmpItemMenu", { fg = P.dim })
	hi("CmpItemKind", { fg = P.dim })
	link("CmpItemKindFunction", "Function")
	link("CmpItemKindMethod", "Function")
	link("CmpItemKindKeyword", "Keyword")
	link("CmpItemKindText", "Normal")
	link("CmpItemKindVariable", "Identifier")
	link("CmpItemKindSnippet", "String")
	link("CmpItemKindClass", "Type")
	link("CmpItemKindInterface", "Type")
	link("CmpItemKindModule", "Identifier")
	link("CmpItemKindProperty", "Identifier")
	link("CmpItemKindField", "Identifier")
	link("CmpItemKindConstant", "Constant")

	-- WhichKey / Notify / Noice (quiet)
	hi("WhichKey", { fg = P.sage })
	hi("WhichKeyGroup", { fg = P.fg1 })
	hi("WhichKeyDesc", { fg = P.fg1 })
	hi("WhichKeySeparator", { fg = P.faint })
	hi("WhichKeyFloat", { bg = P.bg1 })
	hi("WhichKeyBorder", { fg = P.bg3, bg = P.bg1 })
	hi("WhichKeyTitle", { fg = P.sage, bg = P.bg1, gui = "bold" })
	hi("WhichKeyNormal", { bg = P.bg1 })

	hi("NotifyBackground", { bg = P.bg0 })
	hi("NotifyERRORBorder", { fg = P.rose, bg = P.bg0 })
	hi("NotifyWARNBorder", { fg = P.sand, bg = P.bg0 })
	hi("NotifyINFOBorder", { fg = P.bg3, bg = P.bg0 })
	hi("NotifyDEBUGBorder", { fg = P.dim, bg = P.bg0 })
	hi("NotifyTRACEBorder", { fg = P.dim, bg = P.bg0 })
	hi("NotifyERRORTitle", { fg = P.rose, bg = P.bg0, gui = "bold" })
	hi("NotifyWARNTitle", { fg = P.sand, bg = P.bg0, gui = "bold" })
	hi("NotifyINFOTitle", { fg = P.fg1, bg = P.bg0, gui = "bold" })
	hi("NotifyDEBUGTitle", { fg = P.dim, bg = P.bg0, gui = "bold" })
	hi("NotifyTRACETitle", { fg = P.dim, bg = P.bg0, gui = "bold" })
	hi("NotifyERRORIcon", { fg = P.rose, bg = P.bg0 })
	hi("NotifyWARNIcon", { fg = P.sand, bg = P.bg0 })
	hi("NotifyINFOIcon", { fg = P.fg1, bg = P.bg0 })
	hi("NotifyDEBUGIcon", { fg = P.dim, bg = P.bg0 })
	hi("NotifyTRACEIcon", { fg = P.dim, bg = P.bg0 })
	hi("NotifyERRORBody", { fg = P.fg0, bg = P.bg0 })
	hi("NotifyWARNBody", { fg = P.fg0, bg = P.bg0 })
	hi("NotifyINFOBody", { fg = P.fg0, bg = P.bg0 })
	hi("NotifyDEBUGBody", { fg = P.fg0, bg = P.bg0 })
	hi("NotifyTRACEBody", { fg = P.fg0, bg = P.bg0 })

	hi("NoiceCmdline", { fg = P.fg0, bg = P.bg1 })
	hi("NoiceCmdlineIcon", { fg = P.sage })
	hi("NoiceCmdlinePopup", { fg = P.fg0, bg = P.bg1 })
	hi("NoiceCmdlinePopupBorder", { fg = P.bg3, bg = P.bg1 })
	hi("NoiceCmdlinePopupTitle", { fg = P.sage })
	hi("NoiceMini", { fg = P.fg1, bg = P.bg1 })
	hi("NoicePopup", { fg = P.fg0, bg = P.bg1 })
	hi("NoicePopupBorder", { fg = P.bg3, bg = P.bg1 })

	-- Indent / misc
	hi("IblIndent", { fg = "#2E3230" })
	hi("IblScope", { fg = "#454A47" })
	hi("IndentBlanklineChar", { fg = "#2E3230" })
	hi("IndentBlanklineContextChar", { fg = "#454A47" })

	hi("LazyNormal", { bg = P.bg1 })
	hi("MasonNormal", { bg = P.bg1 })
	hi("NormalSB", { fg = P.fg0, bg = P.bg0 })

	-- Dashboard / Alpha
	hi("AlphaHeader", { fg = P.sage })
	hi("AlphaButtons", { fg = P.fg1 })
	hi("AlphaShortcut", { fg = P.sage })
	hi("AlphaFooter", { fg = P.dim })
	hi("DashboardHeader", { fg = P.sage })
	hi("DashboardCenter", { fg = P.fg1 })
	hi("DashboardShortCut", { fg = P.sage })
	hi("DashboardFooter", { fg = P.dim })

	-- RenderMarkdown / headlines if present
	hi("RenderMarkdownCode", { bg = P.bg1 })
	hi("RenderMarkdownCodeInline", { bg = P.bg2 })
	hi("@markup.heading.1.markdown", { fg = P.fg0, gui = "bold" })
	hi("@markup.heading.2.markdown", { fg = P.fg0, gui = "bold" })
	hi("@markup.heading.3.markdown", { fg = P.fg0, gui = "bold" })

	-- Trouble
	hi("TroubleNormal", { fg = P.fg0, bg = P.bg1 })
	hi("TroubleNormalNC", { fg = P.fg1, bg = P.bg1 })

	-- Flash
	hi("FlashLabel", { fg = P.bg0, bg = P.sage, gui = "bold" })
	hi("FlashMatch", { fg = P.fg0, bg = P.bg3 })
	hi("FlashCurrent", { fg = P.bg0, bg = P.sand })
end

return M
