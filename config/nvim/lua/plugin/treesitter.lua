vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	callback = function()
		require("nvim-treesitter.parsers").moonbit = {
			install_info = {
				url = "https://github.com/moonbitlang/tree-sitter-moonbit",
				branch = "main",
				queries = "queries",
			},
		}
	end,
})
return {
	"nvim-treesitter/nvim-treesitter",
	event = "UiEnter",
	build = ":TSUpdate",
	branch = "main",
}
