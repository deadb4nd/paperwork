-- which-key: shows the leader tree while <Space> is held. This is what makes
-- the map in lua/remaps/remaps.lua discoverable instead of something you have to
-- remember. It declares no keys of its own — it reads the `desc` fields off the
-- maps that already exist, so the popup and the cheatsheet can never disagree.
return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		enabled = false,
		opts = {
			preset = "modern",
			delay = 250,
			win = {
				no_overwrite = true,
				bo = { filetype = "help", nobuflisted = true },
				width = { min = 20, max = 40 },
				padding = { 1, 2 },
			},
			-- columns wide enough for "<leader>c + symbols", with breathing
			-- room between them; v3 layout accepts only width and spacing
			layout = { width = { min = 20, max = 34 }, spacing = 2 },
			-- Groups belong in `spec`, not `keys`. `keys` maps lhs -> rhs, so
			-- putting { name = ..., group = ... } there makes which-key call
			-- nvim_replace_termcodes() on a table and throw.
			spec = {
				{ "<leader>a", group = "file tree" },
				{ "<leader>b", group = "buffers" },
				{ "<leader>c", group = "code" },
				{ "<leader>d", group = "diagnostics" },
				{ "<leader>f", group = "find" },
				{ "<leader>g", group = "git" },
				{ "<leader>h", group = "harpoon" },
				{ "<leader>l", group = "live grep" },
				{ "<leader>p", group = "project" },
				{ "<leader>s", group = "session" },
				{ "<leader>t", group = "terminal" },
				{ "<leader>u", group = "ui" },
				{ "<leader>v", group = "view" },
				{ "<leader>w", group = "window" },
				{ "<leader>x", group = "trouble" },
				{ "<leader>y", group = "clipboard" },
				{ "<leader>z", group = "zoom" },
				{ "<leader>/", group = "find" },
				{ "<leader>?", group = "history" },
				{ "<leader>ch", group = "cheatsheet" },
			},
		},
	},
}
