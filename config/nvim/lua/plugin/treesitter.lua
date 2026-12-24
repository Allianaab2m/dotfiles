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
		-- nvim-treesitter 本体には lean が無いので，lean.nvim の作者の実験的な grammar を足す
		require("nvim-treesitter.parsers").lean = {
			install_info = {
				url = "https://github.com/Julian/tree-sitter-lean",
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
		-- godoc.nvim の表示用。Go のコード部分は injections で go パーサーに渡すので、
		-- go パーサーも入れておく（:TSInstall go godoc）
		require("nvim-treesitter.parsers").godoc = {
			install_info = {
				url = "https://github.com/fredrikaverpil/tree-sitter-godoc",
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
