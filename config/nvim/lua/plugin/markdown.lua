return {
	"roerohan/mark.nvim",
	ft = "markdown",
	build = "cd typescript && bun install && bun run build",
	config = function()
		require("mark").setup()
	end,
}
