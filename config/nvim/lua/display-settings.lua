vim.opt.termguicolors = true
vim.opt.ttyfast = true
vim.g.have_nerd_font = true
vim.opt.guicursor = "n-v-c:block"
vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.numberwidth = 3
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
-- Prefer treesitter/ftplugin indentation; smartindent can misbehave in Elixir.
vim.opt.smartindent = false
vim.opt.cindent = false

-- Per-language indentation (Elixir convention is 2 spaces; Go uses tabs by gofmt)
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "elixir", "eelixir", "heex", "surface" },
	callback = function()
		vim.opt_local.tabstop = 2
		vim.opt_local.softtabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.expandtab = true
	end,
})
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "lua", "python", "json", "yaml", "markdown" },
	callback = function()
		vim.opt_local.tabstop = 2
		vim.opt_local.softtabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.expandtab = true
	end,
})
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "go", "gomod", "gowork" },
	callback = function()
		vim.opt_local.tabstop = 4
		vim.opt_local.softtabstop = 4
		vim.opt_local.shiftwidth = 4
		vim.opt_local.expandtab = false
	end,
})
vim.opt.wrap = false
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true                                 -- persist undo history across sessions
vim.opt.undodir = vim.fn.stdpath("data") .. "/undodir"
vim.fn.mkdir(vim.fn.stdpath("data") .. "/undodir", "p") -- ensure dir exists
vim.opt.hlsearch = false
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes:2"
vim.opt.updatetime = 100
vim.opt.colorcolumn = "100"
vim.opt.shortmess:append("sI")
vim.opt.pumblend       = 0
vim.opt.winblend       = 0
vim.opt.pumheight      = 12 -- cap the completion menu so it never towers over the screen
vim.opt.pumwidth       = 40 -- wide enough for LSP signatures, before it starts re-wrapping
vim.opt.showmode       = false -- mode is already on the lualine statusline
vim.opt.splitkeep      = "screen" -- don't let split resizes scroll the viewport
vim.opt.cursorlineopt  = "number,line" -- highlight line + number, but not whole block
vim.opt.smoothscroll   = true -- page-up/down slides instead of jumping (0.12 feature)
vim.opt.winborder      = "rounded" -- default border for every floating window
vim.opt.helpheight     = 12

-- ── Layout & splits ───────────────────────────────────────────────────
vim.opt.splitright     = true -- vertical splits open to the right
vim.opt.splitbelow     = true -- horizontal splits open below
vim.opt.laststatus     = 3    -- single global statusline (required for lualine globalstatus)
vim.opt.cursorline     = true -- highlight the current line
vim.opt.mouse          = "a"  -- mouse support

-- ── Folds (treesitter-driven) ─────────────────────────────────────────
vim.opt.foldmethod     = "expr"
vim.opt.foldexpr       = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel      = 99 -- start with everything unfolded
vim.opt.foldlevelstart = 99
vim.opt.foldenable     = true
vim.opt.foldcolumn     = "1"
vim.opt.fillchars      = {
	eob       = " ",
	fold      = " ",
	foldopen  = "▾",
	foldclose = "▸",
	foldsep   = " ",
}

-- ── Diagnostic UI ─────────────────────────────────────────────────────
local diagnostic_signs = {
	{ name = "DiagnosticSignError", text = " " },
	{ name = "DiagnosticSignWarn", text = " " },
	{ name = "DiagnosticSignInfo", text = " " },
	{ name = "DiagnosticSignHint", text = "󰌵 " },
}
for _, sign in ipairs(diagnostic_signs) do
	vim.fn.sign_define(sign.name, { texthl = sign.name, text = sign.text, numhl = sign.name })
end

vim.diagnostic.config({
	severity_sort    = true,
	virtual_text     = { prefix = "●", source = "if_many", spacing = 2 },
	signs            = true,
	underline        = true,
	update_in_insert = false,
	float            = {
		focusable = true,
		style     = "minimal",
		border    = "rounded",
		source    = "always",
		header    = "",
		prefix    = "",
	},
})

-- ── Yank highlight ────────────────────────────────────────────────────
vim.api.nvim_create_autocmd("TextYankPost", {
	desc     = "Highlight when yanking (copying) text",
	group    = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function() vim.highlight.on_yank() end,
})

-- ── Better native behaviours (no remaps) ────────────────────────────────
vim.opt.ignorecase    = true -- search is case-insensitive...
vim.opt.smartcase     = true -- ...unless the query has an uppercase letter
vim.opt.inccommand    = "nosplit" -- live preview of :s/.../.../ without resizing windows
vim.opt.joinspaces    = false -- J joins with a single space, not two
vim.opt.virtualedit   = "block" -- move vertically in visual-block mode beyond line ends
vim.opt.list          = true
-- Avoid showing visual indentation guides via listchars; use ibl instead.
vim.opt.listchars     = { tab = "  ", trail = "·", nbsp = "␣" }
vim.opt.clipboard     = "unnamedplus"
vim.opt.timeoutlen    = 300 -- faster leader chords (queues are fine without lag)
vim.opt.ttimeoutlen   = 50 -- terminal mode escape, snappy
if vim.fn.executable("rg") == 1 then
	vim.opt.grepprg  = "rg --vimgrep --smart-case"
	vim.opt.grepformat = "%f:%l:%c:%m"
end

-- ── LSP float borders ─────────────────────────────────────────────────
vim.lsp.handlers["textDocument/hover"] = function(err, result, ctx, config)
	return vim.lsp.handlers.hover(err, result, ctx, vim.tbl_deep_extend("force", config or {}, { border = "rounded" }))
end

-- ── Netrw (fallback file browser) ────────────────────────────────────
vim.g.netrw_banner                     = 0 -- hide banner
vim.g.netrw_liststyle                  = 3 -- tree view
vim.g.netrw_browse_split               = 0
vim.g.netrw_winsize                    = 30
vim.g.netrw_altv                       = 1
vim.g.netrw_preview                    = 1

vim.api.nvim_create_autocmd("FileType", {
	pattern  = "netrw",
	callback = function()
		vim.opt_local.laststatus = 0
		vim.opt_local.ruler = false
	end,
})
