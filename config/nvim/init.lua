vim.g.mapleader = " "
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
end
vim.opt.rtp:prepend(lazypath)

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if vim.fn.isdirectory(mason_bin) == 1 and not vim.env.PATH:match(vim.pesc(mason_bin)) then
	vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

local local_bin = vim.fn.expand("~/.local/bin")
if vim.fn.isdirectory(local_bin) == 1 and not vim.env.PATH:match(vim.pesc(local_bin)) then
	vim.env.PATH = local_bin .. ":" .. vim.env.PATH
end

require("remaps.remaps")
require("lazy-settings")
require("display-settings")
require("transparent") -- re-apply transparent backgrounds after every colorscheme
require("after.plugins")

-- Formatting is handled by conform.nvim (format_on_save). Keep Neoformat only for manual use.

-- Minimal filetype tweaks (only what you use).
vim.filetype.add({
	extension = {
		ex = "elixir",
		exs = "elixir",
		heex = "heex",
		eex = "eelixir",
	},
})
vim.cmd.colorscheme("tokyonight-storm")
