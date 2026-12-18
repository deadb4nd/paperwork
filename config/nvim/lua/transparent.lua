-- Keep the editor background transparent, whatever colorscheme is active.
--
-- A colorscheme wipes and redefines highlight groups on every `:colorscheme`,
-- so a one-off `hi Normal guibg=NONE` never sticks. This module re-clears the
-- background of the "canvas" groups after each ColorScheme event (deferred, so
-- it wins over plugins that also restyle highlights on that event).
--
-- Selection/highlight groups (Visual, Search, PmenuSel, CursorLine, lualine
-- sections, ...) are deliberately left alone so they stay readable.

local M = {}

local groups = {
	-- Core canvas
	"Normal",
	"NormalNC",
	"NormalFloat",
	"EndOfBuffer",
	"NonText",
	"Whitespace",
	-- Gutter
	"SignColumn",
	"LineNr",
	"LineNrAbove",
	"LineNrBelow",
	"CursorLineNr",
	"FoldColumn",
	"Folded",
	-- Chrome
	"StatusLine",
	"StatusLineNC",
	"TabLine",
	"TabLineFill",
	"WinBar",
	"WinBarNC",
	"VertSplit",
	"WinSeparator",
	"MsgArea",
	"MsgSeparator",
	-- Floats / popups
	"FloatBorder",
	"Pmenu",
	"PmenuSbar",
	"PmenuThumb",
	-- Plugin surfaces (the ones that paint a background)
	"NvimTreeNormal",
	"NvimTreeNormalNC",
	"NvimTreeEndOfBuffer",
	"NvimTreeSignColumn",
	"NvimTreeLineNr",
	"NvimTreeVertSplit",
	"TelescopeNormal",
	"TelescopeBorder",
	"TelescopePromptNormal",
	"TelescopePromptBorder",
	"TelescopeResultsNormal",
	"TelescopeResultsBorder",
	"TelescopePreviewNormal",
	"TelescopePreviewBorder",
	"WhichKeyNormal",
	"WhichKeyBorder",
	"TroubleNormal",
	"LazyNormal",
}

-- Resolve highlight links first: setting `bg` on a linked group is ignored by
-- Neovim, so copy the target's attributes and break the link instead.
local function effective_hl(name)
	local hl = vim.api.nvim_get_hl(0, { name = name })
	local seen = {}
	while hl.link and hl.link ~= "" and not seen[hl.link] do
		seen[hl.link] = true
		name = hl.link
		hl = vim.api.nvim_get_hl(0, { name = name })
	end
	return hl
end

local function clear_bg(name)
	local hl = effective_hl(name)
	if vim.tbl_isempty(hl) then
		return
	end
	local opts = vim.deepcopy(hl)
	opts.bg = "NONE"
	opts.ctermbg = "NONE"
	opts.link = ""
	vim.api.nvim_set_hl(0, name, opts)
end

local apply = vim.schedule_wrap(function()
	for _, name in ipairs(groups) do
		clear_bg(name)
	end
end)

local augroup = vim.api.nvim_create_augroup("transparent-background", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = augroup, callback = apply })
vim.api.nvim_create_autocmd("OptionSet", {
	group = augroup,
	pattern = "background",
	callback = apply,
})

vim.api.nvim_create_user_command("TransparentApply", apply, {
	desc = "Re-apply transparent backgrounds after a plugin changed highlights",
})

-- Catch the colorscheme applied during startup as well.
apply()

return M
