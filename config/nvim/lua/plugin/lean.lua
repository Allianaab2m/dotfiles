-- lean.nvim が Lean の LSP（lake serve）の起動と infoview を受け持つ．nvim-lspconfig は
-- Lean 4 の設定を持っていないので，vim.lsp.enable には足さない
return {
	"Julian/lean.nvim",
	event = { "BufReadPre *.lean", "BufNewFile *.lean" },
	init = function()
		---@type lean.Config
		vim.g.lean_config = {
			mappings = true,
		}
	end,
}
