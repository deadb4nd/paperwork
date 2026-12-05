-- Motion & animation layer.
--
-- Two things here, both picked so they add visible life without becoming the
-- reason the editor feels slow:
--
--  1. fidget.nvim  — an animated spinner in the statusline while an LSP is
--     working. This is the "alive" signal: without it a background reindex is
--     invisible and the UI just sits there. It was specced as a cmp dependency
--     with `enabled = false` and was never actually installed.
--
--  2. nvim-notify  — animated toasts (slide/fade stages) instead of the
--     default `:h` message spam that dumps text at the bottom of the screen
--     and vanishes.
--
-- Everything is re-themed from vim.g.hearth on ColorScheme, so the animations
-- track <leader>cT instead of hardcoding dark hexes like the dashboard used to.
--
-- Deliberately NOT used: smoothscroll.nvim. Its repo is gone (404), and the
-- replacements all need the kitty keyboard protocol, which does not survive
-- the tmux hop here — TERM is tmux-256color and tmux 3.6b's extended-keys is
-- off, so smooth scroll would silently do nothing. A cursor that glides is
-- also genuinely worse for fast editing. See lua/display-settings.lua for the
-- scroll-smoothing-adjacent settings that are safe instead.

local function palette()
	return vim.g.hearth or require("hearth").variants.night
end

return {
	-- ── fidget: LSP progress spinner ────────────────────────────────────
	{
		"j-hui/fidget.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			progress = {
				-- Animate the spinner, not just swap the glyph. fidget ships 34
				-- patterns; 31 of them actually cycle (verified by polling
				-- animate() across a period and counting distinct frames).
				--
				-- fidget.spinner.animate(pattern, period) takes TWO POSITIONAL
				-- arguments — pattern is a *name or frame array*, not a table
				-- key. Passing {pattern = "earth", period = 2} silently yields
				-- a function that returns nil for every timestamp, so the
				-- statusline spinner just disappears. `dots` is the default and
				-- is the right call here: braille glyphs at statusline size
				-- read as smooth continuous motion, whereas `moon`/`clock` are
				-- wide emoji that jump a whole cell per frame.
				progress_icon = "dots",
				done_icon = "check",

				-- every source, so a non-LSP slow task (the PlatformIO
				-- compiledb regen, Mason installs) animates too — otherwise the
				-- spinner is silent exactly when something is actually slow
				sources = {
					"*",
					mason = { sources = { "mason.progress" } },
				},
				ignore = { "null-ls", "neotest" },

				-- done messages linger briefly then fade, so you can read what
				-- just finished without it pinning the statusline forever
				done_ttl = 3,
				progress_ttl = math.huge,
				render_limit = 16,
			},
		},
		config = function(_, opts)
			require("fidget").setup(opts)

			-- fidget latches its highlight groups once at setup, so re-apply
			-- them after the theme has actually loaded, and on every toggle.
			local function theme()
				local c = palette()
				vim.api.nvim_set_hl(0, "FidgetTask", { fg = c.mist })
				vim.api.nvim_set_hl(0, "FidgetTitle", { fg = c.type, bold = true })
				vim.api.nvim_set_hl(0, "FidgetIcon", { fg = c.accent })
				vim.api.nvim_set_hl(0, "FidgetDone", { fg = c.str })
				vim.api.nvim_set_hl(0, "FidgetTaskText", { fg = c.mist })
				vim.api.nvim_set_hl(0, "FidgetSpinnerTitle", { fg = c.accent, bold = true })
				vim.api.nvim_set_hl(0, "FidgetSpinnerDone", { fg = c.str })
				vim.api.nvim_set_hl(0, "FidgetSpinnerTask", { fg = c.mist })
			end
			theme()

			vim.api.nvim_create_autocmd("ColorScheme", {
				group = vim.api.nvim_create_augroup("hearth-fidget-sync", { clear = true }),
				desc = "Re-theme the fidget spinner for the active day/night variant",
				callback = theme,
			})
		end,
	},

	-- nvim-notify is configured in ui.lua (avoid duplicate plugin specs).
}
