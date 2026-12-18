-- Names the <leader> prefixes. The mappings themselves stay with the plugin or
-- module that owns them (keys = {...} specs, config/keymaps.lua,
-- config/review.lua); only the group labels live here. Leaf mappings get
-- their label from the `desc` on the mapping itself.
return {
	"folke/which-key.nvim",
	cond = not is_vscode(),
	event = "VeryLazy",
	opts = {
		preset = "helix",
		spec = {
			{ "<leader>c", group = "Claude", cond = vim.env.HERDR_ENV == "1" },
			{ "<leader>f", group = "Find" },
			{ "<leader>k", group = "Kotlin" },
			{ "<leader>l", group = "Lazygit / LSP" },
			{ "<leader>m", group = "Markdown" },
			{ "<leader>n", group = "Test" },
			{ "<leader>r", group = "Review" },
			{ "<leader>t", group = "Toggle" },
			{ "<leader>x", group = "Trouble / Quickfix" },
			{ "s", group = "Split" },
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
