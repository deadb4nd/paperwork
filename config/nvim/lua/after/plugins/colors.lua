-- Active colorscheme: hybrid (HoNamDuong/hybrid.nvim).
-- NOTE: lua/focus.lua + colors/focus.vim are unfinished — focus.vim never
-- calls require('focus').apply(), so forcing it just clears all highlights.

function ColorMyPencils(color)
	color = color or "tokyonight-storm"
	vim.cmd.colorscheme(color)
end

return {
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		opts = {
			style = "moon", -- moon (domyślny), storm, night, day
			transparent = false,
			terminal_colors = true,
		},
	},
	{
		"HoNamDuong/hybrid.nvim",
		lazy = false,
		priority = 1000,
		opts = {},
		config = function()
			ColorMyPencils("tokyonight-storm")
		end,
	},
}
