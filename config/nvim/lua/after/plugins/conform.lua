return {
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre", "BufNewFile", "BufReadPre" },
		cmd = { "ConformInfo" },
		keys = {
			{ "<leader>cf", mode = { "n", "x" }, desc = "Format: current buffer/selection" },
		},
		opts = function()
			local util = require("conform.util")
			return {
				notify_on_error = true,
				default_format_opts = {
					lsp_format = "fallback",
				},
				formatters_by_ft = {
					-- Elixir
					elixir = { "mix" },
					eelixir = { "mix" },
					heex = { "mix" },
					surface = { "mix" },
					-- Go
					go = { "goimports", "gofumpt" },
					gomod = { "gofumpt" },
					gowork = { "gofumpt" },
					-- Python
					python = { "ruff_organize_imports", "ruff_format" },
					-- Lua
					lua = { "stylua" },
					-- C/C++
					c = { "clang_format" },
					cpp = { "clang_format" },
					objc = { "clang_format" },
					objcpp = { "clang_format" },
					-- Shell
					sh = { "shfmt" },
					bash = { "shfmt" },
					-- Config/docs you likely still touch
					json = { "prettier" },
					jsonc = { "prettier" },
					yaml = { "prettier" },
					markdown = { "prettier" },
				},
				formatters = {
					mix = {
						-- Prefer mix project root; fall back to file dir for standalone scripts.
						cwd = util.root_file({ "mix.exs", ".formatter.exs" }),
					},
				},
				format_on_save = function(bufnr)
					-- Disable for very large buffers to avoid save hangs.
					local name = vim.api.nvim_buf_get_name(bufnr)
					local ok, stat = pcall(vim.uv.fs_stat, name)
					if ok and stat and stat.size and stat.size > 512 * 1024 then
						return
					end
					return {
						timeout_ms = 3000,
						lsp_format = "fallback",
						quiet = false,
					}
				end,
			}
		end,
	},
}