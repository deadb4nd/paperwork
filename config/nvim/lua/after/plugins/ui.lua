-- Starless UI polish — quiet notifications and discoverable keymaps.
return {
	{
		"folke/noice.nvim",
		event = "VeryLazy",
		dependencies = {
			"MunifTanjim/nui.nvim",
			"rcarriga/nvim-notify",
		},
		opts = {
			lsp = {
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
					["cmp.entry.get_documentation"] = true,
				},
			},
			presets = {
				bottom_search = true,
				command_palette = true,
				long_message_to_split = true,
				lsp_doc_border = true,
			},
			popupmenu = { enabled = false },
			messages = { enabled = true },
			notify = { enabled = true, view = "notify" },
			markdown = { hover = { silent = true } },
		},
	},

	{
		"rcarriga/nvim-notify",
		event = "VeryLazy",
		opts = function()
			return {
				background_colour = require("palette").get().bg0,
				render = "compact",
				stages = "fade_in_slide_out",
				timeout = 2500,
				max_width = 64,
				top_down = true,
				icons = {
					ERROR = "󰅙",
					WARN = "󰀪",
					INFO = "󰋽",
					DEBUG = "󰃤",
					TRACE = "󰃣",
				},
			}
		end,
		config = function(_, opts)
			local notify = require("notify")
			notify.setup(opts)
			vim.notify = notify
		end,
	},

	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "modern",
			win = {
				border = "rounded",
				padding = { 1, 2 },
			},
			icons = { mappings = true },
		},
		config = function(_, opts)
			local wk = require("which-key")
			wk.setup(opts)
			wk.add({
				{ "<leader>f", group = "Find" },
				{ "<leader>p", group = "Project" },
				{ "<leader>g", group = "Git" },
				{ "<leader>c", group = "Code" },
				{ "<leader>t", group = "Trouble" },
				{ "<leader>h", group = "Harpoon" },
				{ "<leader>r", group = "Refactor" },
				{ "<leader>u", group = "UI" },
				{ "<leader>w", group = "Workspace" },
			})
		end,
	},
}
