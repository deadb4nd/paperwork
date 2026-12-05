return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000,
		opts = {
			flavour = "mocha",
			transparent_background = false,
			term_colors = true,
			custom_highlights = function(colors)
				return {
					Visual = { bg = colors.overlay0 },
					-- Force visible CMP selection regardless of integration/plugin overrides.
					PmenuSel = { bg = colors.blue, fg = colors.base, bold = true },
					CmpSel = { bg = colors.blue, fg = colors.base, bold = true },
					CmpItemAbbrSelected = { fg = colors.base, bold = true, bg = "NONE" },
					CmpItemAbbrMatchSelected = { fg = colors.base, bold = true, bg = "NONE" },
					CmpItemAbbrMatchFuzzySelected = { fg = colors.base, bold = true, bg = "NONE" },
					CmpItemMenuSelected = { fg = colors.surface1, bg = "NONE" },
				}
			end,
			integrations = {
				-- Disabled: we set explicit Cmp highlights in cmp.lua so selection stays visible.
				cmp = false,
				gitsigns = true,
				nvimtree = true,
				treesitter = true,
				telescope = { enabled = true },
				native_lsp = { enabled = true },
				mini = { enabled = true },
			},
		},
	},
}
