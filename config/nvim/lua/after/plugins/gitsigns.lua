return {
	{
		"lewis6991/gitsigns.nvim",
		event = "BufReadPre",
		opts = {
			signs = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
				untracked = { text = "▎" },
			},
			signs_staged = {
				add = { text = "▎" },
				change = { text = "▎" },
				delete = { text = "" },
				topdelete = { text = "" },
				changedelete = { text = "▎" },
			},
			current_line_blame = false,
			current_line_blame_opts = {
				virt_text = true,
				virt_text_pos = "eol",
				delay = 800,
			},
			on_attach = function(bufnr)
				local gs = package.loaded.gitsigns
				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
				end
				map("n", "]h", gs.next_hunk, "Next Hunk")
				map("n", "[h", gs.prev_hunk, "Prev Hunk")
				-- map("n", "<leader>gp", gs.preview_hunk, "Git Preview Hunk")
				-- map("n", "<leader>gb", function() gs.blame_line({ full = false }) end, "Git Blame Line")
				-- map("n", "<leader>gB", function() gs.blame_line({ full = true }) end, "Git Blame (full)")
				-- map("n", "<leader>gr", gs.reset_hunk, "Git Reset Hunk")
				-- map("n", "<leader>gR", gs.reset_buffer, "Git Reset Buffer")
				-- map("n", "<leader>gS", gs.stage_hunk, "Git Stage Hunk")
				-- map("n", "<leader>gu", gs.undo_stage_hunk, "Git Undo Stage")
				-- map("n", "<leader>gd", gs.diffthis, "Git Diff")
			end,
		},
	},
}
