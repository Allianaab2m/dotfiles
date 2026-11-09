return {
	dir = "~/ghq/github.com/Allianaab2m/beryl.vim",
	name = "beryl.vim",
	priority = 1000,
	lazy = vim.env.NVIM_COLORSCHEME ~= "beryl",
	cond = not is_vscode(),
	opts = {
		transparent = false,
	},
	config = function(_, opts)
		require("beryl").setup(opts)
		if vim.env.NVIM_COLORSCHEME == "beryl" then
			vim.cmd.colorscheme("beryl")
		end
	end,
}
