-- Starless start screen — clean wordmark, no corny ASCII art.
return {
	{
		"goolord/alpha-nvim",
		event = "VimEnter",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
			"nvim-lua/plenary.nvim",
		},
		config = function()
			local alpha = require("alpha")
			local dashboard = require("alpha.themes.dashboard")

			dashboard.section.header.val = {
				"",
				"  S T A R L E S S  ",
				"  0xSxtrless  ",
				"",
			}
			dashboard.section.header.opts.hl = "AlphaHeader"
			dashboard.section.header.opts.position = "center"

			dashboard.section.buttons.val = {
				dashboard.button("f", "  Find File", ":Telescope find_files<CR>"),
				dashboard.button("r", "  Recent Files", ":Telescope oldfiles<CR>"),
				dashboard.button("g", "  Live Grep", ":Telescope live_grep<CR>"),
				dashboard.button("n", "  New File", ":enew<CR>"),
				dashboard.button("c", "  Edit Config", ":edit $MYVIMRC<CR>"),
				dashboard.button("q", "  Quit", ":qa<CR>"),
			}
			dashboard.section.buttons.opts.spacing = 1

			dashboard.section.footer.val = {
				"",
				"Starless · 0xSxtrless",
				"",
			}
			dashboard.section.footer.opts.hl = "AlphaFooter"

			alpha.setup(dashboard.opts)

			vim.api.nvim_create_autocmd("FileType", {
				pattern = "alpha",
				callback = function()
					vim.opt_local.statusline = ""
					vim.opt_local.number = false
					vim.opt_local.relativenumber = false
					vim.opt_local.cursorline = false
					vim.opt_local.signcolumn = "no"
				end,
			})
		end,
	},
}
