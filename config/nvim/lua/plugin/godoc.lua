-- `go doc` をピッカーから引く。ピッカーは他と揃えて Snacks を使う（Telescope は入れていない）。
return {
	"fredrikaverpil/godoc.nvim",
	version = "*",
	dependencies = { "folke/snacks.nvim" },
	cmd = { "GoDoc" },
	keys = {
		{ "<leader>fd", "<cmd>GoDoc<cr>", desc = "Find Go Doc" },
	},
	opts = {
		picker = {
			type = "snacks",
		},
		adapters = {
			{
				name = "go",
				opts = {
					-- パーサーは lua/plugin/treesitter.lua で登録している
					get_syntax_info = function()
						return { filetype = "godoc", language = "godoc" }
					end,
				},
			},
		},
	},
}
