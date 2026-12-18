-- Lualine — quiet, near-monochrome. Only the mode pill carries a soft accent.
return {
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local c = require("palette").get()
			local p = {
				bg0 = c.bg0,
				bg1 = c.bg1,
				bg2 = c.bg2,
				fg = c.fg,
				dim = c.light_grey,
				muted = c.grey,
				sage = c.green,
				sand = c.yellow,
				rose = c.red,
				blue = c.blue,
			}

			-- Transparent theme: no section backgrounds, so the statusline
			-- inherits the terminal's transparency. Mode keeps its accent via
			-- the foreground instead of a solid pill (dark-on-transparent text
			-- would be unreadable).
			local theme = {
				normal = {
					a = { fg = p.sage, bg = "NONE", gui = "bold" },
					b = { fg = p.dim, bg = "NONE" },
					c = { fg = p.dim, bg = "NONE" },
				},
				insert = { a = { fg = p.blue, bg = "NONE", gui = "bold" } },
				visual = { a = { fg = p.sand, bg = "NONE", gui = "bold" } },
				replace = { a = { fg = p.rose, bg = "NONE", gui = "bold" } },
				command = { a = { fg = p.blue, bg = "NONE", gui = "bold" } },
				terminal = { a = { fg = p.cyan, bg = "NONE", gui = "bold" } },
				inactive = {
					a = { fg = p.muted, bg = "NONE" },
					b = { fg = p.muted, bg = "NONE" },
					c = { fg = p.muted, bg = "NONE" },
				},
			}

			require("lualine").setup({
				options = {
					theme = theme,
					globalstatus = true,
					component_separators = { left = "", right = "" },
					section_separators = { left = "", right = "" },
					disabled_filetypes = { statusline = { "dashboard", "alpha", "starter" } },
				},
				sections = {
					lualine_a = { "mode" },
					lualine_b = {
						{ "branch", icon = "", color = { fg = p.dim } },
						{
							"diff",
							symbols = { added = "+", modified = "~", removed = "-" },
							diff_color = {
								added = { fg = p.dim },
								modified = { fg = p.dim },
								removed = { fg = p.dim },
							},
						},
					},
					lualine_c = { { "filename", path = 1, color = { fg = p.dim }, symbols = { modified = " ●", readonly = "  ", unnamed = "[scratch]" } } },
					lualine_x = {
						{
							"diagnostics",
							symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" },
							diagnostics_color = {
								error = { fg = p.rose },
								warn = { fg = p.sand },
								info = { fg = p.blue },
								hint = { fg = p.muted },
							},
						},
						{ "filetype", icon_only = false, color = { fg = p.muted } },
					},
					lualine_y = { { "progress", color = { fg = p.muted } } },
					lualine_z = { { "location", color = { fg = p.dim } } },
				},
				inactive_sections = {
					lualine_c = { { "filename", path = 1 } },
					lualine_x = { "location" },
				},
				extensions = { "nvim-tree", "trouble", "quickfix", "lazy", "mason" },
			})
		end,
	},
}
