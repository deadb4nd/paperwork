-- Central colour palette for plugins (lualine, noice, notify, etc.).
-- Reads the active Focus palette when present, otherwise returns a calm
-- monochrome fallback. Keeps plugin colors aligned with the colorscheme.

local fallback = {
	none = "NONE",
	black = "#202221",
	bg0 = "#202221",
	bg1 = "#262928",
	bg2 = "#2D302F",
	bg3 = "#3A3E3B",
	bg_d = "#1C1E1D",
	bg_blue = "#AFC4D4",
	bg_yellow = "#D6C9A6",
	fg = "#D8DCD6",
	purple = "#C5BDD4",
	green = "#A9C3A2",
	orange = "#D6C9A6",
	blue = "#AFC4D4",
	yellow = "#D6C9A6",
	cyan = "#AECFC6",
	red = "#D8B0B0",
	grey = "#777D78",
	light_grey = "#B9BDB8",
}

local M = {}

function M.get()
	local p = vim.g.focus_palette
	if type(p) == "table" then
		return {
			none = "NONE",
			black = p.bg0 or fallback.black,
			bg0 = p.bg0 or fallback.bg0,
			bg1 = p.bg1 or fallback.bg1,
			bg2 = p.bg2 or fallback.bg2,
			bg3 = p.bg3 or fallback.bg3,
			bg_d = p.bg0 or fallback.bg_d,
			bg_blue = p.blue or fallback.bg_blue,
			bg_yellow = p.sand or fallback.bg_yellow,
			fg = p.fg0 or fallback.fg,
			purple = p.blue or fallback.purple,
			green = p.sage or fallback.green,
			orange = p.sand or fallback.orange,
			blue = p.blue or fallback.blue,
			yellow = p.sand or fallback.yellow,
			cyan = p.blue or fallback.cyan,
			red = p.rose or fallback.red,
			grey = p.dim or fallback.grey,
			light_grey = p.fg1 or fallback.light_grey,
		}
	end
	return fallback
end

return M
