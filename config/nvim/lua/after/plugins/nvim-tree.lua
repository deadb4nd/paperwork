return {
	{
		"nvim-tree/nvim-tree.lua",
		cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus" },
		keys = {
			{ "<leader>a", "<cmd>NvimTreeToggle<cr>", desc = "Toggle File Tree" },
		},
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			view = {
				width = 32,
				side = "left",
				preserve_window_proportions = true,
			},
			renderer = {
				root_folder_label = false,
				highlight_git = true,
				highlight_opened_files = "name",
				indent_markers = {
					enable = true,
					icons = { corner = "└", edge = "│", item = "│", bottom = "─", none = " " },
				},
				icons = {
					show = { file = true, folder = true, git = true },
					glyphs = {
						default = "",
						symlink = "",
						git = {
							unstaged = "✗",
							staged = "✓",
							unmerged = "",
							renamed = "➜",
							untracked = "★",
							deleted = "",
							ignored = "◌",
						},
					},
				},
			},
			git = { enable = true, ignore = false, timeout = 400 },
			filters = {
				dotfiles = false,
				custom = { ".DS_Store", "__pycache__" },
			},
			actions = {
				open_file = { quit_on_open = false, resize_window = true },
			},
		},
	},
}
