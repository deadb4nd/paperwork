return {
	{
		"nvim-telescope/telescope.nvim",
		event = "VeryLazy",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
				cond = function()
					return vim.fn.executable("make") == 1
				end,
			},
			{ "nvim-telescope/telescope-ui-select.nvim" },
			{ "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
		},
		config = function()
			local telescope = require("telescope")
			local actions = require("telescope.actions")
			local actions_layout = require("telescope.actions.layout")

			-- ── cwd guard ────────────────────────────────────────────────
			-- gen_from_file crashes with "path: expected string, got nil" when
			-- nvim's cwd no longer exists (deleted/moved dir), because
			-- vim.uv.cwd() returns nil. Walk up to the nearest existing
			-- ancestor (or $HOME) and inject it as an explicit cwd.
			local function fallback_cwd()
				local p = vim.uv.cwd() or vim.env.PWD
				while p and p ~= "" and p ~= "/" do
					if vim.uv.fs_stat(p) then
						return p
					end
					p = p:match("^(.*)/[^/]*$")
				end
				return vim.env.HOME or "/"
			end

			local function guarded_cwd(opts)
				local cwd = vim.uv.cwd()
				if cwd and vim.uv.fs_stat(cwd) then
					return opts
				end
				local fallback = fallback_cwd()
				vim.notify(
					"Current directory is missing; searching from " .. fallback,
					vim.log.levels.WARN
				)
				return vim.tbl_deep_extend("force", opts or {}, { cwd = fallback })
			end

			-- ── Setup ─────────────────────────────────────────────────────
			-- (Telescope* highlights are themed by hearth natively.)
			telescope.setup({
				defaults = {
					prompt_prefix = "  ▸ ",
					selection_caret = "  ▸ ",
					entry_prefix = "    ",
					multi_icon = " 󰄬 ",

					border = true,
					borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },

					results_title = " Results ",
					prompt_title = " Starless ",
					preview_title = "",

					sorting_strategy = "ascending",
					layout_strategy = "horizontal",
					layout_config = {
						horizontal = {
							prompt_position = "top",
							preview_width = 0.62,
							mirror = false,
						},
						width = 0.92,
						height = 0.87,
						preview_cutoff = 1,
					},

					winblend = 0,
					color_devicons = true,
					set_env = { ["COLORTERM"] = "truecolor" },
					scroll_strategy = "cycle",
					selection_strategy = "reset",
					path_display = { "truncate" },

					file_sorter = require("telescope.sorters").get_fuzzy_file,
					generic_sorter = require("telescope.sorters").get_generic_fuzzy_sorter,

					vimgrep_arguments = {
						"rg",
						"--color=never",
						"--no-heading",
						"--with-filename",
						"--line-number",
						"--column",
						"--smart-case",
						"--hidden",
						"--glob=!.git/*",
						"--respect-gitignore",
					},

					file_ignore_patterns = {
						"%.git/",
						"node_modules/",
						"%.DS_Store",
						"__pycache__/",
						"%.tox/",
						"%.venv/",
						"venv/",
						"env/",
						"ENV/",
						"dist/",
						"build/",
						"target/",
						"vendor/",
						"%.lock",
						"%.tmp",
						"%.log",
						"%.sqlite",
						"%.db",
						"%.cache/",
						"%.idea/",
						"%.vscode/",
						"%.swp",
						"%.swo",
						"~$",
					},

					mappings = {
						i = {
							["<C-j>"] = actions.move_selection_next,
							["<C-k>"] = actions.move_selection_previous,
							["<C-n>"] = actions.cycle_history_next,
							["<C-p>"] = actions.cycle_history_prev,
							["<C-u>"] = actions.preview_scrolling_up,
							["<C-d>"] = actions.preview_scrolling_down,
							["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
							["<M-q>"] = actions.send_to_qflist + actions.open_qflist,
							["<M-p>"] = actions_layout.toggle_preview,
							["<C-_>"] = actions.which_key,
							["<Esc>"] = actions.close,
							["<CR>"] = actions.select_default,
							["<C-x>"] = actions.select_horizontal,
							["<C-v>"] = actions.select_vertical,
							["<C-t>"] = actions.select_tab,
						},
						n = {
							["<C-j>"] = actions.move_selection_next,
							["<C-k>"] = actions.move_selection_previous,
							["<C-u>"] = actions.preview_scrolling_up,
							["<C-d>"] = actions.preview_scrolling_down,
							["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
							["<M-q>"] = actions.send_to_qflist + actions.open_qflist,
							["q"] = actions.close,
							["<M-p>"] = actions_layout.toggle_preview,
							["?"] = actions.which_key,
							["<CR>"] = actions.select_default,
							["<C-x>"] = actions.select_horizontal,
							["<C-v>"] = actions.select_vertical,
							["<C-t>"] = actions.select_tab,
							["j"] = actions.move_selection_next,
							["k"] = actions.move_selection_previous,
							["H"] = actions.move_to_top,
							["M"] = actions.move_to_middle,
							["L"] = actions.move_to_bottom,
							["gg"] = actions.move_to_top,
							["G"] = actions.move_to_bottom,
						},
					},
				},

				pickers = {
					find_files = {
						previewer = true,
						hidden = true,
						find_command = vim.fn.executable("fd") == 1 and {
							"fd",
							"--type",
							"f",
							"--hidden",
							"--follow",
							"--exclude",
							".git",
							"--ignore-file",
							".gitignore",
						} or nil,
					},
					git_files = { show_untracked = true, previewer = true },
					buffers = {
						previewer = true,
						sort_lastused = true,
						sort_mru = true,
						mappings = {
							i = { ["<C-d>"] = actions.delete_buffer },
							n = { ["dd"] = actions.delete_buffer },
						},
					},
					oldfiles = { previewer = true },
					live_grep = { previewer = true, additional_args = { "--hidden", "--respect-gitignore" } },
					grep_string = { previewer = true, additional_args = { "--hidden", "--respect-gitignore" } },
					current_buffer_fuzzy_find = { previewer = true },
					lsp_references = { previewer = true, initial_mode = "normal" },
					lsp_definitions = { previewer = true, initial_mode = "normal" },
					lsp_document_symbols = { previewer = true },
					lsp_workspace_symbols = { previewer = true },
					diagnostics = { previewer = true, initial_mode = "normal" },
					help_tags = { previewer = true },
					man_pages = { previewer = true },
					commands = { previewer = true },
					colorscheme = { enable_preview = true },
				},

				extensions = {
					fzf = {
						fuzzy = true,
						override_generic_sorter = true,
						override_file_sorter = true,
						case_mode = "smart_case",
					},
					["ui-select"] = {
						require("telescope.themes").get_cursor({
							border = true,
							borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
							winblend = 0,
							previewer = false,
							layout_config = { width = 0.4, height = 0.4 },
						}),
					},
				},
			})

			pcall(telescope.load_extension, "fzf")
			pcall(telescope.load_extension, "ui-select")

			-- ── Keymaps ───────────────────────────────────────────────────
			local builtin = require("telescope.builtin")

			vim.keymap.set("n", "<leader>pf", function()
				vim.fn.system("git rev-parse --is-inside-work-tree")
				if vim.v.shell_error == 0 then
					builtin.git_files(guarded_cwd({ show_untracked = true }))
				else
					builtin.find_files(guarded_cwd())
				end
			end, { desc = " Find Files / Git Files" })

			vim.keymap.set("n", "<leader>pF", function()
				builtin.find_files(guarded_cwd())
			end, { desc = " Find All Files" })
			vim.keymap.set("n", "<leader>/", function()
				builtin.current_buffer_fuzzy_find({ previewer = false })
			end, { desc = " Fuzzy Find (Buffer)" })
			vim.keymap.set("n", "<leader>l", function()
				builtin.live_grep({ grep_open_files = true, additional_args = { "--hidden", "--respect-gitignore" } })
			end, { desc = " Live Grep (Open Files)" })
			vim.keymap.set("n", "<leader>L", function()
				builtin.live_grep({ additional_args = { "--hidden", "--respect-gitignore" } })
			end, { desc = " Live Grep (Project)" })

			vim.keymap.set("n", "<leader>fo", builtin.oldfiles, { desc = " Old Files (Recent)" })
			vim.keymap.set("n", "<leader>?", builtin.oldfiles, { desc = " History" })
			vim.keymap.set("n", "<leader>b", builtin.buffers, { desc = "󰓩 Buffers" })
			vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = " Help Tags" })
			vim.keymap.set("n", "<leader>fc", builtin.commands, { desc = " Commands" })
			vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = " Keymaps" })
			vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = " Diagnostics" })
			vim.keymap.set("n", "<leader>fr", builtin.resume, { desc = " Resume" })
			vim.keymap.set("n", "<leader>fs", builtin.lsp_document_symbols, { desc = " Document Symbols" })
			vim.keymap.set("n", "<leader>fS", builtin.lsp_workspace_symbols, { desc = " Workspace Symbols" })
			vim.keymap.set("n", "<leader>fw", builtin.grep_string, { desc = " Grep Word" })
			vim.keymap.set("n", "<leader>gc", builtin.git_commits, { desc = " Commits" })
			vim.keymap.set("n", "<leader>gb", builtin.git_branches, { desc = " Branches" })
			vim.keymap.set("n", "<leader>gs", builtin.git_status, { desc = " Status" })
		end,
	},
}
