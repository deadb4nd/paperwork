-- Starless lualine — clean, professional, cobalt as the only loud signal.
return {
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local p = {
				bg0 = "#1D2129",
				bg1 = "#232A35",
				bg2 = "#2A3342",
				bg3 = "#343F52",
				fg = "#EAF0FA",
				dim = "#B8C4D6",
				muted = "#6C7A92",
				cobalt = "#64B5FF",
				ice = "#79D7E3",
				sage = "#97D4A6",
				amber = "#EBCB8B",
				lavender = "#C7A6FF",
				rose = "#FF869A",
			}

			local starless = {
				normal = {
					a = { fg = p.bg0, bg = p.cobalt, gui = "bold" },
					b = { fg = p.fg, bg = p.bg2 },
					c = { fg = p.dim, bg = p.bg1 },
				},
				insert = { a = { fg = p.bg0, bg = p.sage, gui = "bold" } },
				visual = { a = { fg = p.bg0, bg = p.lavender, gui = "bold" } },
				replace = { a = { fg = p.bg0, bg = p.rose, gui = "bold" } },
				command = { a = { fg = p.bg0, bg = p.amber, gui = "bold" } },
				terminal = { a = { fg = p.bg0, bg = p.ice, gui = "bold" } },
				inactive = {
					a = { fg = p.muted, bg = p.bg1 },
					b = { fg = p.muted, bg = p.bg1 },
					c = { fg = p.muted, bg = p.bg1 },
				},
			}

			require("lualine").setup({
				options = {
					theme = starless,
					globalstatus = true,
					component_separators = { left = "", right = "" },
					section_separators = { left = "", right = "" },
					disabled_filetypes = { statusline = { "dashboard", "alpha", "starter" } },
				},
				sections = {
					lualine_a = { "mode" },
					lualine_b = {
						{ "branch", icon = "" },
						{ "diff", symbols = { added = " ", modified = " ", removed = " " } },
					},
					lualine_c = { { "filename", path = 1, symbols = { modified = " ●", readonly = "  ", unnamed = "[scratch]" } } },
					lualine_x = {
						{ "diagnostics", symbols = { error = " ", warn = " ", info = " ", hint = " " } },
						{ "filetype", icon_only = false },
						"encoding",
						"fileformat",
					},
					lualine_y = { "progress" },
					lualine_z = { "location" },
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
