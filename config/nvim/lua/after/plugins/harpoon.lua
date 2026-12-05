return {
	{
		"ThePrimeagen/harpoon",
		event = "VeryLazy",
		build = ":Make",
		config = function()
			local ui = require("harpoon.ui")

			-- Deliberately NOT `<leader>s`: that chord is the session namespace and
			-- remaps.lua already owns the whole <leader>h* harpoon section. Binding
			-- it in two places meant the winner depended on plugin load order.
			-- Slots 1-4 deliberately stay off <C-j/k/l> — those are window movement
			-- and are hot enough that stealing them costs more than it saves.
			vim.keymap.set("n", "<C-e>", ui.toggle_quick_menu, { desc = "Harpoon: quick menu" })
		end,
	},
	{ "normen/vim-pio", event = "VeryLazy" },
}