return {
	"rachartier/tiny-inline-diagnostic.nvim",
	-- tiny は LspAttach でバッファに attach する．VeryLazy で読むと，起動の速い LSP（emela など）が
	-- 先に attach して取り逃がし，そのバッファでは何も出ない．LspAttach で読めば lazy.nvim が同じ
	-- イベントを配り直してくれる
	event = "LspAttach",
	priority = 1000,
	config = function()
		require("tiny-inline-diagnostic").setup({
			preset = "powerline",
			options = {
				show_source = {
					enabled = true,
				},
			},
		})
		vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics
	end,
}
