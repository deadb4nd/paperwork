-- Starless: theme is owned by colors/starless.vim + lua/starless.lua.
-- This module keeps legacy plugin compatibility and strips bold noise.
local function no_bold(highlights)
	for _, h in pairs(highlights) do
		if type(h) == "table" then
			h.bold = false
			if type(h.style) == "table" then
				h.style.bold = false
			elseif h.style == "bold" then
				h.style = nil
			end
		end
	end
end

local function clear_bold()
	for name, h in pairs(vim.api.nvim_get_hl(0, {})) do
		if type(h) == "table" and h.bold and not h.link then
			-- Keep CMP selection readable; this module previously stripped all bold.
			local keep = name == "PmenuSel" or name == "CmpSel" or name:match("^Cmp.*Selected$")
			if not keep then
				h.bold = false
				vim.api.nvim_set_hl(0, name, h)
			end
		end
	end
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = function() vim.defer_fn(clear_bold, 0) end })
vim.api.nvim_create_autocmd("VimEnter", { callback = function() vim.defer_fn(clear_bold, 300) end })
vim.api.nvim_create_autocmd("User", { pattern = "LazyLoad", callback = function() vim.defer_fn(clear_bold, 0) end })

function ColorMyPencils(color)
	vim.cmd.colorscheme(color)
	vim.defer_fn(clear_bold, 0)
end

return {}
