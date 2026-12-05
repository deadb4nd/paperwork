-- ═══════════════════════════════════════════════════════════════════════════
--  HEARTH — a saturated, high-contrast coding theme in two interchangeable
--  variants (night / day).
--
--  Design brief: *warm* dark, not blue-grey. The canvas is a near-black with a
--  faint warm cast, and hue is spent generously on syntax roles because that
--  is what makes a theme readable at a glance during a long session: you find
--  the string because it is green, not because it is *not* grey.
--
--  The palette is split warm-left / cool-right so neighbouring token classes
--  never collide:
--
--      keywords · control flow ......... ember   (the signature accent)
--      functions · methods ............. gold
--      types · classes · storage ....... mint
--      strings · regexp ................ lime
--      numbers · constants · booleans .. sky
--      macros · tags · namespaces ...... violet
--      attributes · labels ............. rose
--
--  Every foreground is verified against its own canvas with WCAG 2.1: all
--  syntax roles clear 4.5:1 (AA) in both variants, body text clears 15:1, and
--  only line numbers sit at AA-large because they are meant to recede. See the
--  contrast table at the bottom of this file.
--
--    night — canvas #100E0D, body text 16.19:1
--    day   — canvas #FAF7F2, body text 16.81:1
--
--  The palette is mirrored verbatim in ~/.config/alacritty/alacritty.toml and
--  ~/.tmux.conf so the whole desktop reads as one machine.
-- ═══════════════════════════════════════════════════════════════════════════
local M = {}

M.captures = {}
M.variants = {}
M.order = { "night", "day" }
M.current = "night"

-- ── NIGHT ─────────────────────────────────────────────────────────────────
local NIGHT = {
	-- surfaces: warm-shifted near-blacks, so the canvas reads as "coal",
	-- not as the usual blue-tinted editor background
	bg0 = "#100E0D", -- canvas
	bg1 = "#191614", -- surface / floats
	bg2 = "#221E1B", -- raised / panels
	bg3 = "#332C27", -- borders
	bg4 = "#1C1817", -- cursorline
	bg5 = "#26211E", -- hover / yank
	sel = "#4A3D35", -- selection

	-- text
	fg0 = "#F2EAE3", -- body            16.19:1
	fg1 = "#BFB3A8", -- dim text         9.38:1
	cm = "#8A7C70", -- comments        4.77:1
	lne = "#78695E", -- line numbers    3.65:1  (AA-large, by design)

	-- accents: warm-left / cool-right, all verified >= 6.3:1 on the canvas
	accent = "#FF9E64", -- keywords / control / cursor    9.47:1
	fn = "#FFC46B", -- functions / methods              12.25:1
	type = "#7FE3C4", -- types / storage / preproc      12.55:1
	str = "#B4E86E", -- strings / regexp               13.49:1
	num = "#5CC8FF", -- numbers / constants            10.23:1
	builtin = "#B69CFF", -- builtins / macros / tags      8.42:1
	label = "#FF8FCB", -- attributes / special           9.21:1
	err = "#FF5C5C", -- errors / deletes                6.36:1
	warn = "#FFB454", -- warnings / todos               10.92:1
	info = "#6FD3E8", -- info                            11.15:1
	hint = "#9FB4FF", -- hints                            9.58:1
	mist = "#9C9188", -- operators / punctuation         6.25:1
}

-- ── DAY ───────────────────────────────────────────────────────────────────
-- Same hue map on paper. Accents darken rather than brighten, so the two
-- variants read as the same system in two lighting conditions.
local DAY = {
	bg0 = "#FAF7F2",
	bg1 = "#F2EEE7",
	bg2 = "#EAE5DC",
	bg3 = "#D2CBC0",
	bg4 = "#F0EBE2",
	bg5 = "#E4DED3",
	sel = "#D6CCBC",

	fg0 = "#1A1614", -- body            16.81:1
	fg1 = "#4A423B", -- dim text         9.21:1
	cm = "#6E645C", -- comments         5.40:1
	lne = "#7E7268", -- line numbers     4.37:1  (AA-large, by design)

	accent = "#AC4708", --  5.37:1
	fn = "#7E5200", --  6.35:1
	type = "#0E6650", --  6.47:1
	str = "#426908", --  6.04:1
	num = "#0A5885", --  7.15:1
	builtin = "#5538B2", --  7.57:1
	label = "#9C2561", --  6.89:1
	err = "#B21F15", --  6.34:1
	warn = "#7E4E00", --  6.60:1
	info = "#105A6D", --  7.26:1
	hint = "#3747A5", --  7.54:1
	mist = "#544B43", --  7.97:1
}

-- Legacy role names some older plugin specs referenced. Kept so a stale
-- reference resolves to a colour instead of silently rendering nothing.
for _, P in ipairs({ NIGHT, DAY }) do
	P.gold = P.fn
	P.amber = P.warn
	P.ember = P.accent
	P.fire = P.err
	P.sun = P.warn
	P.moss = P.type
	P.lagoon = P.info
	P.sky = P.num
	P.slate = P.mist
	P.plum = P.builtin
	P.rose = P.label
	P.violet = P.builtin
	P.mint = P.type
	P.lime = P.str
	P.danger = P.err
end

M.variants = { night = NIGHT, day = DAY }

local H = function(hi, opts)
	local set = {}
	for _, k in ipairs({ "fg", "bg", "sp" }) do
		if opts[k] then
			set[k] = opts[k]
		end
	end
	if opts.gui then
		set["bold"] = false
		set["italic"] = false
		set["underline"] = false
		set["strikethrough"] = false
		for _, a in ipairs(vim.split(opts.gui, ",")) do
			set[a] = true
		end
	end
	vim.api.nvim_set_hl(0, hi, set)
	if hi:sub(1, 1) == "@" then
		M.captures[hi] = true
	end
end

local L = function(hi, target)
	vim.api.nvim_set_hl(0, hi, { link = target })
	if hi:sub(1, 1) == "@" then
		M.captures[hi] = true
	end
end

-- Neovim's treesitter highlighter looks up the *fully* qualified name
-- `@<capture>.<lang>` and this build has no fallback from the language suffix
-- back to the bare `@<capture>` -- so a theme that only defines
-- `@function.call` renders nothing at all. Mirror every capture into one link
-- per installed parser.
local function link_languages()
	local langs = {}
	for _, path in ipairs(vim.api.nvim_get_runtime_file("parser/*.so", true)) do
		langs[vim.fn.fnamemodify(path, ":t:r")] = true
	end
	local names = vim.tbl_keys(langs)
	table.sort(names)
	-- `:colorscheme` wipes highlight groups before sourcing us, so only skip
	-- the rebuild when the mirror is provably still in place for these parsers
	if M.mirror == table.concat(names, ",") and vim.api.nvim_get_hl_id_by_name("@comment.python") ~= 0 then
		return
	end
	for hi in pairs(M.captures) do
		for _, lang in ipairs(names) do
			vim.api.nvim_set_hl(0, hi .. "." .. lang, { link = hi })
		end
	end
	M.mirror = table.concat(names, ",")
end

--- @param variant "night"|"day"|nil  defaults to the currently applied one
function M.apply(variant)
	variant = variant or M.current
	local P = M.variants[variant]
	if not P then
		vim.notify("hearth: unknown variant '" .. tostring(variant) .. "'", vim.log.levels.ERROR)
		return
	end
	M.current = variant

	vim.o.background = variant == "day" and "light" or "dark"
	vim.g.colors_name = variant == "day" and "hearth-day" or "hearth"
	-- plugin specs read this to build variant-aware highlights
	vim.g.hearth = P
	vim.g.hearth_variant = variant

	-- ── Base ───────────────────────────────────────────────────────────
	H("Normal", { fg = P.fg0, bg = P.bg0 })
	H("NormalFloat", { fg = P.fg0, bg = P.bg1 })
	H("NormalNC", { fg = P.fg1, bg = P.bg0 })
	H("EndOfBuffer", { fg = P.bg0 })
	H("ColorColumn", { bg = P.bg2 })
	H("Conceal", { fg = P.cm })
	H("Cursor", { fg = P.bg0, bg = P.accent })
	H("lCursor", { fg = P.bg0, bg = P.fg1 })
	H("TermCursor", { fg = P.bg0, bg = P.accent })
	H("TermCursorNC", { fg = P.bg0, bg = P.mist })
	H("CursorLine", { bg = P.bg4 })
	H("CursorLineNr", { fg = P.accent, gui = "bold" })
	H("LineNr", { fg = P.lne })
	H("LineNrAbove", { fg = P.lne })
	H("LineNrBelow", { fg = P.lne })
	H("SignColumn", { fg = P.cm, bg = P.bg0 })
	H("FoldColumn", { fg = P.cm, bg = P.bg0 })
	H("Folded", { fg = P.cm, bg = P.bg2 })
	H("FoldMarker", { fg = P.accent, gui = "bold" })
	H("VertSplit", { fg = P.bg3, bg = P.bg0 })
	H("WinSeparator", { fg = P.bg3, bg = P.bg0 })
	H("StatusLine", { fg = P.fg1, bg = P.bg1 })
	H("StatusLineNC", { fg = P.lne, bg = P.bg1 })
	H("TabLine", { fg = P.fg1, bg = P.bg1 })
	H("TabLineSel", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("TabLineFill", { bg = P.bg1 })
	-- 0.11+ split these out of CursorLine; without them the fold column cell on
	-- the cursor line is painted with no background at all
	H("CursorLineFold", { fg = P.lne, bg = P.bg4 })
	H("CursorLineSign", { fg = P.cm, bg = P.bg4 })
	H("WinBar", { fg = P.fg0, bg = P.bg0, gui = "bold" })
	H("WinBarNC", { fg = P.lne, bg = P.bg0 })
	H("MsgArea", { fg = P.fg0 })
	H("MsgSeparator", { fg = P.bg3, bg = P.bg0 })

	-- ── Popup / completion ─────────────────────────────────────────────
	H("Pmenu", { fg = P.fg0, bg = P.bg2 })
	H("PmenuSel", { fg = P.fg0, bg = P.sel, gui = "bold" })
	H("PmenuKind", { fg = P.type })
	H("PmenuKindSel", { fg = P.bg0, bg = P.sel, gui = "bold" })
	H("PmenuExtra", { fg = P.cm })
	H("PmenuExtraSel", { fg = P.fg1, bg = P.sel, gui = "bold" })
	H("PmenuSbar", { bg = P.bg2 })
	H("PmenuThumb", { bg = P.cm })
	H("PmenuMatch", { fg = P.accent, gui = "bold" })
	H("PmenuMatchSel", { fg = P.accent, gui = "bold" })
	H("FloatBorder", { fg = P.bg3, bg = P.bg1 })
	H("FloatTitle", { fg = P.bg0, bg = P.bg1, sp = P.accent, gui = "bold" })

	-- ── Search / visual ────────────────────────────────────────────────
	H("Search", { fg = P.bg0, bg = P.num, gui = "bold" })
	H("CurSearch", { fg = P.bg0, bg = P.warn, gui = "bold" })
	H("IncSearch", { fg = P.bg0, bg = P.warn, gui = "bold" })
	H("Substitute", { fg = P.bg0, bg = P.err, gui = "bold" })
	H("Visual", { fg = P.fg0, bg = P.sel })
	H("VisualNOS", { fg = P.fg0, bg = P.sel })
	H("MatchParen", { fg = P.warn, gui = "bold" })

	-- ── Standard groups no real colorscheme leaves out ────────────────
	H("WildMenu", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("Ignore", { fg = P.cm })
	H("TitleBar", { fg = P.fg1, bg = P.bg1 })
	H("TitleBarNC", { fg = P.cm, bg = P.bg1 })
	H("ToolbarLine", { bg = P.bg0 })
	H("ToolbarButton", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("ToolbarLineNC", { bg = P.bg0 })

	-- ── Messages ───────────────────────────────────────────────────────
	H("Question", { fg = P.type, gui = "bold" })
	H("MoreMsg", { fg = P.str, gui = "bold" })
	H("ModeMsg", { fg = P.fn, gui = "bold" })
	H("WarningMsg", { fg = P.warn, gui = "bold" })
	H("ErrorMsg", { fg = P.err, gui = "bold" })
	H("Title", { fg = P.accent, gui = "bold" })
	H("Directory", { fg = P.type, gui = "bold" })

	-- ── Syntax ─────────────────────────────────────────────────────────
	H("Comment", { fg = P.cm })
	H("SpecialComment", { fg = P.cm, gui = "italic,bold" })
	H("Constant", { fg = P.num })
	H("String", { fg = P.str })
	H("Character", { fg = P.str })
	H("Number", { fg = P.num })
	H("Boolean", { fg = P.num })
	H("Float", { fg = P.num })
	H("Identifier", { fg = P.fg0 })
	H("Function", { fg = P.fn })
	H("Statement", { fg = P.accent, gui = "bold" })
	H("Conditional", { fg = P.accent })
	H("Repeat", { fg = P.accent })
	H("Label", { fg = P.label })
	H("Operator", { fg = P.mist })
	H("Keyword", { fg = P.accent, gui = "bold" })
	H("Exception", { fg = P.err })
	H("PreProc", { fg = P.type })
	H("Include", { fg = P.type })
	H("Define", { fg = P.type })
	H("Macro", { fg = P.builtin })
	H("PreCondit", { fg = P.type })
	H("Type", { fg = P.type })
	H("StorageClass", { fg = P.type })
	H("Structure", { fg = P.type })
	H("Typedef", { fg = P.type })
	H("Special", { fg = P.label })
	H("SpecialChar", { fg = P.num })
	H("Delimiter", { fg = P.mist })
	H("Tag", { fg = P.builtin })
	H("Error", { fg = P.err })
	H("Todo", { fg = P.bg0, bg = P.warn, gui = "bold" })
	H("Underlined", { fg = P.accent, gui = "underline" })
	H("NonText", { fg = P.bg3 })
	H("SpecialKey", { fg = P.mist })
	H("Whitespace", { fg = P.bg3 })

	-- ── Diagnostics ─────────────────────────────────────────────────────
	-- The virtual text sits at full accent strength: an error you cannot read
	-- at a glance is an error you will ship past.
	H("DiagnosticError", { fg = P.err })
	H("DiagnosticWarn", { fg = P.warn })
	H("DiagnosticInfo", { fg = P.fn })
	H("DiagnosticHint", { fg = P.type })
	H("DiagnosticOk", { fg = P.str })
	H("DiagnosticUnnecessary", { fg = P.cm })
	H("DiagnosticDeprecated", { fg = P.cm, gui = "strikethrough" })
	H("DiagnosticUnderlineError", { sp = P.err, gui = "underline" })
	H("DiagnosticUnderlineWarn", { sp = P.warn, gui = "underline" })
	H("DiagnosticUnderlineInfo", { sp = P.fn, gui = "underline" })
	H("DiagnosticUnderlineHint", { sp = P.type, gui = "underline" })
	H("DiagnosticVirtualTextError", { fg = P.err, gui = "bold" })
	H("DiagnosticVirtualTextWarn", { fg = P.warn, gui = "bold" })
	H("DiagnosticVirtualTextInfo", { fg = P.fn, gui = "bold" })
	H("DiagnosticVirtualTextHint", { fg = P.type, gui = "bold" })
	H("DiagnosticSignError", { fg = P.err, bg = P.bg0 })
	H("DiagnosticSignWarn", { fg = P.warn, bg = P.bg0 })
	H("DiagnosticSignInfo", { fg = P.fn, bg = P.bg0 })
	H("DiagnosticSignHint", { fg = P.type, bg = P.bg0 })
	H("DiagnosticFloatingError", { fg = P.err })
	H("DiagnosticFloatingWarn", { fg = P.warn })
	H("DiagnosticFloatingInfo", { fg = P.fn })
	H("DiagnosticFloatingHint", { fg = P.type })
	H("DiagnosticUnnecessaryError", { fg = P.cm })
	H("DiagnosticUnnecessaryWarn", { fg = P.cm })
	H("DiagnosticUnnecessaryInfo", { fg = P.cm })
	H("DiagnosticUnnecessaryHint", { fg = P.cm })
	H("DiagnosticDeprecatedError", { fg = P.err, gui = "strikethrough" })
	H("DiagnosticDeprecatedWarn", { fg = P.warn, gui = "strikethrough" })
	H("DiagnosticDeprecatedInfo", { fg = P.fn, gui = "strikethrough" })
	H("DiagnosticDeprecatedHint", { fg = P.type, gui = "strikethrough" })

	-- ── LSP ────────────────────────────────────────────────────────────
	H("LspReferenceText", { fg = P.bg0, bg = P.builtin })
	H("LspReferenceRead", { fg = P.bg0, bg = P.builtin })
	H("LspReferenceWrite", { fg = P.bg0, bg = P.label })
	H("LspCodeLens", { fg = P.cm, gui = "italic" })
	H("LspCodeLensSeparator", { fg = P.bg3 })
	H("LspInlayHint", { fg = P.mist, bg = P.bg1 })
	H("LspSignatureActiveParameter", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("LspInfoBorder", { fg = P.fn, bg = P.bg1, sp = P.fn })

	-- ── Git / diff ─────────────────────────────────────────────────────
	-- A diff is the single most important thing you read while shipping a
	-- change, so adds/dels get a real background, not just a tinted glyph.
	H("GitSignsAdd", { fg = P.str })
	H("GitSignsChange", { fg = P.warn })
	H("GitSignsDelete", { fg = P.err })
	H("GitSignsAddPreview", { fg = P.str })
	H("GitSignsChangePreview", { fg = P.warn })
	H("GitSignsDeletePreview", { fg = P.err })
	H("GitSignsAddLn", { fg = P.str })
	H("GitSignsChangeLn", { fg = P.warn })
	H("GitSignsDeleteLn", { fg = P.err })
	H("GitSignsAddInline", { bg = P.bg5 })
	H("GitSignsChangeInline", { bg = P.bg5 })
	H("GitSignsDeleteInline", { bg = P.bg5 })
	H("DiffAdd", { fg = P.str, bg = P.bg2 })
	H("DiffChange", { fg = P.warn, bg = P.bg2 })
	H("DiffDelete", { fg = P.err, bg = P.bg2 })
	H("DiffText", { fg = P.bg0, bg = P.num, gui = "bold" })
	H("added", { fg = P.str })
	H("changed", { fg = P.warn })
	H("removed", { fg = P.err })

	-- ── Quickfix / folding ─────────────────────────────────────────────
	H("QuickFixLine", { bg = P.sel, gui = "bold" })
	H("qfLineNr", { fg = P.accent })
	H("qfFileName", { fg = P.type })
	H("FoldedLine", { fg = P.cm, bg = P.bg2 })

	-- ── Treesitter ─────────────────────────────────────────────────────
	H("@annotation", { fg = P.type, gui = "italic" })
	H("@attribute", { fg = P.label })
	H("@boolean", { fg = P.num })
	H("@character", { fg = P.str })
	H("@character.special", { fg = P.num })
	L("@comment", "Comment")
	H("@comment.note", { fg = P.cm, gui = "bold" })
	H("@comment.todo", { fg = P.bg0, bg = P.warn, gui = "bold" })
	H("@comment.error", { fg = P.err, gui = "bold" })
	H("@comment.warning", { fg = P.warn, gui = "bold" })
	H("@conditional", { fg = P.accent })
	H("@constant", { fg = P.num })
	H("@constant.builtin", { fg = P.builtin, gui = "bold" })
	H("@constant.macro", { fg = P.builtin })
	H("@constructor", { fg = P.type })
	H("@debug", { fg = P.err, gui = "bold" })
	H("@define", { fg = P.type })
	H("@error", { fg = P.err, gui = "bold" })
	H("@exception", { fg = P.err })
	H("@field", { fg = P.num })
	H("@float", { fg = P.num })
	H("@function", { fg = P.fn })
	H("@function.builtin", { fg = P.type, gui = "bold" })
	H("@function.call", { fg = P.fn })
	H("@function.macro", { fg = P.builtin })
	H("@function.method", { fg = P.fn })
	H("@function.method.call", { fg = P.fn })
	H("@keyword", { fg = P.accent })
	H("@keyword.function", { fg = P.accent, gui = "bold" })
	H("@keyword.import", { fg = P.type, gui = "bold" })
	H("@keyword.operator", { fg = P.accent })
	H("@keyword.return", { fg = P.accent, gui = "bold" })
	H("@keyword.type", { fg = P.type })
	H("@keyword.modifier", { fg = P.accent })
	H("@keyword.conditional", { fg = P.accent })
	H("@keyword.conditional.ternary", { fg = P.accent })
	H("@keyword.exception", { fg = P.err })
	H("@keyword.repeat", { fg = P.accent })
	H("@keyword.directive", { fg = P.accent })
	H("@keyword.directive.define", { fg = P.builtin })
	H("@keyword.coroutine", { fg = P.accent })
	H("@keyword.debug", { fg = P.builtin })
	H("@label", { fg = P.label })
	H("@macro", { fg = P.builtin })
	H("@method", { fg = P.fn })
	H("@method.call", { fg = P.fn })
	H("@namespace", { fg = P.builtin })
	-- module/import names: python `import os`, go/cmake/rust module paths
	H("@module", { fg = P.type, gui = "bold" })
	H("@module.builtin", { fg = P.mist })
	H("@interface", { fg = P.type })
	H("@property", { fg = P.num })
	H("@variable.member", { fg = P.num })
	H("@variable.global", { fg = P.mist })
	-- `@none`/`@nospell` must stay colourless: python's query paints them over
	-- the whole of an f-string interpolation to reset the inherited string colour so
	-- the captures *inside* the braces can win. `@nospell` is applied at
	-- treesitter+1 priority, so giving it a colour would bury those inner
	-- captures instead of clearing them.
	L("@spell", "Spell")
	L("@nospell", "@none")
	H("@none", {})
	H("@number", { fg = P.num })
	H("@operator", { fg = P.mist })
	H("@parameter", { fg = P.mist })
	H("@parameter.reference", { fg = P.mist })
	H("@punctuation.bracket", { fg = P.mist })
	H("@punctuation.delimiter", { fg = P.mist })
	H("@punctuation.special", { fg = P.num })
	H("@repeat", { fg = P.accent })
	H("@storageclass", { fg = P.type })
	H("@string", { fg = P.str })
	H("@string.documentation", { fg = P.str, gui = "italic" })
	H("@string.escape", { fg = P.accent, gui = "bold" })
	H("@string.regexp", { fg = P.type, gui = "bold" })
	H("@string.special", { fg = P.num })
	H("@string.special.url", { fg = P.builtin, gui = "underline" })
	H("@string.special.path", { fg = P.builtin })
	H("@symbol", { fg = P.num })
	H("@tag", { fg = P.builtin })
	H("@tag.attribute", { fg = P.label })
	H("@tag.builtin", { fg = P.builtin })
	H("@tag.delimiter", { fg = P.cm })
	H("@text", { fg = P.fg0 })
	H("@text.danger", { fg = P.err, gui = "bold" })
	H("@text.warning", { fg = P.warn, gui = "bold" })
	H("@text.note", { fg = P.type })
	H("@text.error", { fg = P.err, gui = "bold" })
	H("@text.literal", { fg = P.str })
	H("@text.math", { fg = P.num })
	H("@text.reference", { fg = P.accent, gui = "bold" })
	H("@text.title", { fg = P.accent, gui = "bold" })
	H("@text.environment", { fg = P.type })
	H("@text.emphasis", { fg = P.label, gui = "italic" })
	H("@text.strong", { fg = P.fg0, gui = "bold" })
	H("@text.strike", { fg = P.cm, gui = "strikethrough" })
	H("@text.underline", { gui = "underline" })
	H("@text.uri", { fg = P.type, gui = "underline" })
	H("@type", { fg = P.type })
	H("@type.builtin", { fg = P.type, gui = "bold" })
	H("@type.definition", { fg = P.type })
	H("@type.qualifier", { fg = P.accent })
	H("@variable", { fg = P.fg0 })
	H("@variable.builtin", { fg = P.builtin })
	H("@variable.parameter", { fg = P.mist })
	H("@variable.parameter.builtin", { fg = P.builtin })
	H("@diff.plus", { fg = P.str })
	H("@diff.minus", { fg = P.err })
	H("@diff.delta", { fg = P.warn })
	H("@comment.documentation", { fg = P.cm, gui = "italic" })
	H("@number.float", { fg = P.num })
	H("@attribute.builtin", { fg = P.builtin })
	H("@conceal", { fg = P.bg0 }) -- concealed text stays invisible

	-- ── Markdown / markup ──────────────────────────────────────────────
	H("@markup.heading", { fg = P.accent, gui = "bold" })
	H("@markup.heading.1", { fg = P.accent, gui = "bold" })
	H("@markup.heading.2", { fg = P.fn, gui = "bold" })
	H("@markup.heading.3", { fg = P.type, gui = "bold" })
	H("@markup.heading.4", { fg = P.str, gui = "bold" })
	H("@markup.heading.5", { fg = P.num, gui = "bold" })
	H("@markup.heading.6", { fg = P.builtin, gui = "bold" })
	H("@markup.strong", { fg = P.fg0, gui = "bold" })
	H("@markup.italic", { fg = P.label, gui = "italic" })
	H("@markup.underline", { gui = "underline" })
	H("@markup.strikethrough", { fg = P.cm, gui = "strikethrough" })
	H("@markup.raw", { fg = P.str })
	H("@markup.raw.block", { fg = P.str, bg = P.bg1 })
	H("@markup.link", { fg = P.type, gui = "underline" })
	H("@markup.link.label", { fg = P.fn })
	H("@markup.link.url", { fg = P.builtin, gui = "underline" })
	H("@markup.quote", { fg = P.cm, gui = "italic" })
	H("@markup.list", { fg = P.accent })
	H("@markup.list.checked", { fg = P.str })
	H("@markup.list.unchecked", { fg = P.mist })
	H("@markup.math", { fg = P.num })

	-- ── Telescope ──────────────────────────────────────────────────────
	H("TelescopePromptNormal", { fg = P.fg0, bg = P.bg0 })
	H("TelescopePromptBorder", { fg = P.accent, bg = P.bg0 })
	H("TelescopePromptTitle", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("TelescopePromptPrefix", { fg = P.accent, gui = "bold" })
	H("TelescopeResultsNormal", { fg = P.fg0, bg = P.bg0 })
	H("TelescopeResultsBorder", { fg = P.bg3, bg = P.bg0 })
	H("TelescopeResultsTitle", { fg = P.bg0, bg = P.bg2, gui = "bold" })
	H("TelescopePreviewNormal", { fg = P.fg0, bg = P.bg0 })
	H("TelescopePreviewBorder", { fg = P.bg3, bg = P.bg0 })
	H("TelescopePreviewTitle", { fg = P.bg0, bg = P.bg2, gui = "bold" })
	H("TelescopeSelection", { fg = P.bg0, bg = P.sel, gui = "bold" })
	H("TelescopeSelectionCaret", { fg = P.bg0, bg = P.sel, gui = "bold" })
	H("TelescopeMultiSelection", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("TelescopeMatching", { fg = P.accent, gui = "bold" })
	H("TelescopePreviewLine", { bg = P.bg2 })
	H("TelescopePreviewMatch", { fg = P.warn, gui = "bold" })

	-- ── nvim-tree ──────────────────────────────────────────────────────
	H("NvimTreeNormal", { fg = P.fg0, bg = P.bg0 })
	H("NvimTreeNormalNC", { fg = P.fg1, bg = P.bg0 })
	H("NvimTreeNormalFloat", { fg = P.fg0, bg = P.bg1 })
	H("NvimTreeEndOfBuffer", { fg = P.bg3, bg = P.bg0 })
	H("NvimTreeWinSeparator", { fg = P.bg3, bg = P.bg0 })
	H("NvimTreeEmptyFolderName", { fg = P.cm })
	H("NvimTreeFolderIcon", { fg = P.fn })
	H("NvimTreeFolderName", { fg = P.fn, gui = "bold" })
	H("NvimTreeOpenedFile", { fg = P.accent, gui = "bold" })
	H("NvimTreeIndentMarker", { fg = P.bg3 })
	H("NvimTreeRootFolder", { fg = P.accent, gui = "bold" })
	H("NvimTreeSpecialFile", { fg = P.builtin })
	H("NvimTreeExecFile", { fg = P.str, gui = "bold" })
	H("NvimTreeImageFile", { fg = P.label })
	H("NvimTreeSymlink", { fg = P.label })
	H("NvimTreeGitDirty", { fg = P.warn })
	H("NvimTreeGitStaged", { fg = P.str })
	H("NvimTreeGitNew", { fg = P.str })
	H("NvimTreeGitDeleted", { fg = P.err })
	H("NvimTreeGitRenamed", { fg = P.type })
	H("NvimTreeGitIgnored", { fg = P.cm })
	H("NvimTreeModifiedFile", { fg = P.warn, gui = "bold" })

	-- ── indent-blankline / flash / misc ────────────────────────────────
	H("IblIndent", { fg = P.bg3 })
	H("IblScope", { fg = P.num })
	H("IndentBlanklineChar", { fg = P.bg3 })
	L("IndentBlanklineContextStart", "IblScope")
	L("IndentBlanklineContextChar", "IblScope")
	H("FlashMatch", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("FlashCurrent", { fg = P.bg0, bg = P.warn, gui = "bold" })
	H("FlashLabel", { fg = P.bg0, bg = P.num, gui = "bold" })
	H("FlashBackdrop", { fg = P.cm, gui = "bold" })
	H("YankHighlight", { bg = P.sel })
	H("HighlightColorsVirtual", { fg = P.accent, bg = "NONE", gui = "bold" })
	H("WhichKey", { fg = P.accent, gui = "bold" })
	H("WhichKeyGroup", { fg = P.fn })
	H("WhichKeySeparator", { fg = P.cm })
	H("WhichKeyDesc", { fg = P.fg0 })
	H("WhichKeyValue", { fg = P.mist })
	H("WinPickCursorLine", { bg = P.bg4 })
	H("TroubleNormalFloat", { fg = P.fg0, bg = P.bg1 })
	H("TroubleNormal", { fg = P.fg0, bg = P.bg1 })
	H("TroubleText", { fg = P.fg0 })
	H("TroubleCount", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("TroubleLocation", { fg = P.fn })
	H("TroublePreview", { fg = P.fg0 })
	H("TroubleSource", { fg = P.cm })
	H("TroubleCode", { fg = P.num })
	H("TroubleFile", { fg = P.type })

	-- ── alpha dashboard ────────────────────────────────────────────────
	H("AlphaHeader", { fg = P.accent, gui = "bold" })
	H("AlphaHeaderHighlight", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("AlphaFooter", { fg = P.cm })
	H("AlphaButtons", { fg = P.fg1 })
	H("AlphaShortcut", { fg = P.accent })
	H("AlphaKeyPrefix", { fg = P.label, gui = "bold" })
	H("AlphaMru", { fg = P.accent, gui = "bold" })
	H("AlphaMruFilename", { fg = P.fg1 })
	H("AlphaPrompt", { fg = P.type })
	H("AlphaQuote", { fg = P.cm })

	-- ── oil.nvim ───────────────────────────────────────────────────────
	H("OilDir", { fg = P.fn, gui = "bold" })
	H("OilFile", { fg = P.fg0 })
	H("OilEnter", { fg = P.accent, gui = "bold" })
	H("OilLink", { fg = P.type, gui = "underline" })
	H("OilLinkTarget", { fg = P.builtin, gui = "underline" })
	H("OilOrphanLink", { fg = P.err, gui = "underline" })
	H("OilOrphanLinkTarget", { fg = P.err, gui = "bold,underline" })
	H("OilSocket", { fg = P.warn })
	H("OilTrashSourcePath", { fg = P.cm })
	H("OilVtext", { fg = P.cm })
	H("OilPreviewCursor", { fg = P.bg0, bg = P.accent, gui = "bold" })

	-- ── nvim-navic / barbecue winbar ───────────────────────────────────
	H("NavicText", { fg = P.mist })
	H("NavicSeparator", { fg = P.bg3 })
	H("NavicIcons", { fg = P.fn })
	H("BarbecueNormal", { fg = P.fg0, bg = P.bg0 })
	H("BarbecueInactive", { fg = P.lne, bg = P.bg0 })
	H("BarbecueEllipsis", { fg = P.bg3 })
	H("BarbecueSeparator", { fg = P.bg3 })
	H("BarbecueModified", { fg = P.err, gui = "bold" })
	H("BarbecueDirname", { fg = P.mist })
	H("BarbecueBasename", { fg = P.fg0, gui = "bold" })
	H("BarbecueContext", { fg = P.mist })

	-- ── harpoon ────────────────────────────────────────────────────────
	H("HarpoonWindow", { fg = P.accent, bg = P.bg1 })
	H("HarpoonCurrent", { fg = P.accent, bg = P.bg1 })
	H("HarpoonCurrentFile", { fg = P.bg0, bg = P.accent, gui = "bold" })
	H("HarpoonActive", { fg = P.accent, gui = "bold" })
	H("HarpoonInactive", { fg = P.cm })
	H("HarpoonNumberActive", { fg = P.accent, gui = "bold" })
	H("HarpoonNumberInactive", { fg = P.lne })

	-- ── dressing.nvim ──────────────────────────────────────────────────
	H("DressingInput", { fg = P.fg0 })
	H("DressingWindow", { fg = P.fg1 })
	H("DressingSelect", { fg = P.fg0, bg = P.sel })
	H("DressingSelectIdx", { fg = P.cm, bg = P.sel })
	H("DressingHighlight", { fg = P.accent, gui = "bold" })

	-- ── toggleterm ─────────────────────────────────────────────────────
	H("TerminalNormal", { fg = P.fg0, bg = P.bg0 })
	H("TerminalNormalNC", { fg = P.fg1, bg = P.bg0 })
	H("TerminalCursor", { fg = P.bg0, bg = P.accent })
	H("TerminalCursorNC", { fg = P.bg0, bg = P.mist })

	-- ── Spell ──────────────────────────────────────────────────────────
	H("SpellBad", { sp = P.err, gui = "underline" })
	H("SpellCap", { sp = P.warn, gui = "underline" })
	H("SpellLocal", { sp = P.type, gui = "underline" })
	H("SpellRare", { sp = P.builtin, gui = "underline" })

	link_languages()

	-- Emit ColorScheme ourselves.
	--
	-- colors/hearth*.vim call this function directly instead of relying on
	-- `:colorscheme` to finish the job, and they assign g:colors_name here.
	-- Neovim only fires ColorScheme for a colorscheme file that sets
	-- g:colors_name *during* the :colorscheme load, so with this arrangement
	-- the event never fired at all — every plugin that re-themes itself from
	-- vim.g.hearth on ColorScheme (dashboard, notify toasts, fidget,
	-- highlight-colors) silently kept stale values after <leader>cT. Those
	-- groups read as nil because `highlight clear` in the .vim file wiped
	-- them and nothing put them back.
	--
	-- Deferred: the .vim file still calls `highlight clear` and
	-- hearth_lsp.setup() after apply() returns, which would otherwise undo
	-- anything a ColorScheme listener sets here.
	vim.schedule(function()
		vim.api.nvim_exec_autocmds("ColorScheme", {
			pattern = vim.g.colors_name,
			modeline = false,
		})
	end)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  Verified contrast, WCAG 2.1, against each variant's own canvas.
--
--    role      NIGHT / #100E0D      DAY / #FAF7F2
--    fg0 body    16.19 : 1           16.81 : 1
--    fg1 dim      9.38 : 1            9.21 : 1
--    cm  comment  4.77 : 1            5.40 : 1
--    lne linenr   3.65 : 1  AA-lg     4.37 : 1  AA-lg
--    accent kw    9.47 : 1            5.37 : 1
--    fn  func    12.25 : 1            6.35 : 1
--    type types  12.55 : 1            6.47 : 1
--    str  string 13.49 : 1            6.04 : 1
--    num  number 10.23 : 1            7.15 : 1
--    builtin      8.42 : 1            7.57 : 1
--    label        9.21 : 1            6.89 : 1
--    err          6.36 : 1            6.34 : 1
--    warn        10.92 : 1            6.60 : 1
--    info        11.15 : 1            7.26 : 1
--    hint         9.58 : 1            7.54 : 1
--    mist op      6.25 : 1            7.97 : 1
--
--  Surface separation and selection legibility, so the raised panels and the
--  selection block are visible without shouting:
--
--    pair                NIGHT    DAY
--    bg1/bg0 (panel)      1.07    1.08
--    bg2/bg0 (raised)     1.16    1.17
--    bg3/bg0 (border)     1.40    1.51
--    sel/bg0              1.84    1.49
--    fg0/sel              8.78   11.31
--
--  Deliberately low. Panels read as depth, not as colour, and the surfaces stay
--  tightly banded (1.07-1.40) so a long session is not full of large tonal
--  blocks fighting the code. The thing that has to be unmissable is the text on
--  top of it, and fg0-on-sel is 8.78 / 11.31 — so a selection is easy to read
--  even though the selection itself is quiet. Ember (accent) is reserved for
--  cursor, active window, active pane and the mode pill: exactly one lit
--  element per region of the screen, so "where am I" needs no thought.
--
--  Every syntax role clears WCAG AA (4.5:1) in both variants; body text clears
--  AAA (7:1) by a wide margin. The only AA-large entry is the line number,
--  which is meant to recede. Regenerate with the same formula if you retune a
--  hex — nvim itself can do it: :lua print(vim.inspect(vim.api.nvim_get_hl(0,{})))
-- ═══════════════════════════════════════════════════════════════════════════

return M