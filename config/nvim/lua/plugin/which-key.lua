-- Names the <leader> prefixes. The mappings themselves stay with the plugin or
-- module that owns them (keys = {...} specs, config/keymaps.lua,
-- config/review.lua); only the group labels live here.
return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		spec = {
			{ "<leader>c", group = "Claude", cond = vim.env.HERDR_ENV == "1" },
			{ "<leader>f", group = "Find" },
			{ "<leader>l", group = "Lazygit" },
			{ "<leader>r", group = "Review" },
			{ "<leader>t", group = "Toggle" },
			{ "<leader>x", group = "Trouble / Quickfix" },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer Local Keymaps",
		},
	},
}
