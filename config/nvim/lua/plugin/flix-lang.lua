return {
	"flix/nvim",
	name = "flix",
	lazy = false,
	ft = "flix",
	config = function()
		require("flix").setup({
			jar = "/nix/store/1qcx0wqbrwn9jlbqsmn6fpfajxaxndsq-flix-0.73.0/share/java/flix/flix.jar",
		})
		vim.lsp.enable("flix")
	end,
}
