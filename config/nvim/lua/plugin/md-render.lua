return {
	"delphinus/md-render.nvim",
	version = "*",
	cmd = "MdRender",
	init = function()
		-- 既定は 80 桁で頭打ちになり、広い窓だと左に寄る。窓幅いっぱいまで使う
		vim.g.md_render_max_width = 9999
	end,
	dependencies = {
		{ "nvim-tree/nvim-web-devicons", version = "*" }, -- optional: file type icons in code blocks
		{ "delphinus/budoux.lua", version = "*" }, -- optional: CJK phrase-level line breaking
	},
	keys = {
		{ "<leader>mp", "<Plug>(md-render-preview)", desc = "Markdown preview (toggle)" },
		{ "<leader>mt", "<Plug>(md-render-preview-tab)", desc = "Markdown preview in tab (toggle)" },
		{ "<leader>ms", "<cmd>vert MdRender split<CR>", desc = "Markdown preview (vsplit)" },
		{ "<leader>md", "<Plug>(md-render-demo)", desc = "Markdown render demo" },
	},
}
