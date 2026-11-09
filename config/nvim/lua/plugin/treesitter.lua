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
		-- emela.vim と同じローカルの checkout から build する．:TSUpdate emela で
		-- 作業ツリーの grammar を取り込み、queries は symlink なので編集がそのまま効く
		require("nvim-treesitter.parsers").emela = {
			install_info = {
				path = "~/ghq/github.com/emela-lang/emela",
				location = "editors/tree-sitter-emela",
				queries = "editors/tree-sitter-emela/queries",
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
