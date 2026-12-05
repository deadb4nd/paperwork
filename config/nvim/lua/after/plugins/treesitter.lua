return {
	{
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local parsers = {
				"bash",
				"lua",
				"luadoc",
				"vim",
				"vimdoc",
				"python",
				"go",
				"gomod",
				"gosum",
				"gowork",
				"elixir",
				"heex",
				"eex",
				"markdown",
				"markdown_inline",
				"json",
				"yaml",
				"toml",
			}

			require("nvim-treesitter").install(parsers)

			-- nvim-treesitter main no longer enables highlighting for you.
			-- Start it per buffer; pcall keeps filetypes without a parser quiet.
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("starless-treesitter", { clear = true }),
				callback = function(args)
					if vim.bo[args.buf].buftype ~= "" then
						return
					end
					pcall(vim.treesitter.start, args.buf)
				end,
			})
		end,
	},
}
