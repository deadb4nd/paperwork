local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git", "clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		{ import = "after.plugins" },
	},
	change_detection = {
		enable = false,
		notify = false,
	},
	checker = { enabled = false },
	concurrency = 2,
	-- ── UI ────────────────────────────────────────────────────────────────
	ui = {
		border      = "rounded",
		title       = " Plugins",
		title_pos   = "center",
		size        = { width = 0.85, height = 0.85 },
		pills       = true,
		-- Real nerd-font glyphs. These were all set to a bare "  " before,
		-- which is why :Lazy looked like an unstyled list of names.
		icons = {
			cmd        = "  ",
			config     = " ",
			event      = " ",
			ft         = " ",
			init       = " ",
			import     = " ",
			keys       = " ",
			lazy       = " ",
			loaded     = " ",
			not_loaded = " ",
			plugin     = " ",
			runtime    = " ",
			require    = " ",
			source     = " ",
			start      = " ",
			task       = " ",
			list       = { "●", "➜", "★", "‒" },
		},
		custom_keys = {},
	},
	-- ── Performance ───────────────────────────────────────────────────────
	performance = {
		cache = { enabled = true },
		reset_packpath = true,
		rtp = {
			-- Only the genuinely dead weight goes in here.
			--
			-- `syntax`, `ftplugin`, `matchit`, `spellfile_plugin` and `tar`
			-- were all disabled before. That is not free: treesitter.lua
			-- deliberately falls back to legacy :syntax highlighting for
			-- filetypes with no installed parser, and with `syntax` off there
			-- was nothing to fall back to — those buffers rendered unstyled.
			-- Disabling `ftplugin` also cost every filetype its own options,
			-- and `matchit` took `%`/`%d` jumping with it, which matters a
			-- lot when you live in HTML/Jinja templates.
			disabled_plugins = {
				"2html_plugin",
				"bugreport",
				"compiler",
				"getscript",
				"getscriptPlugin",
				"gzip",
				"logipat",
				"optwin",
				"rplugin",
				"rrhelper",
				"synmenu",
				"tohtml",
				"tutor",
				"vimball",
				"vimballPlugin",
				"zip",
				"zipPlugin",
			},
		},
	},
})
