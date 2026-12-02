-- One key family for Neovim windows and herdr panes.
-- The herdr side needs `herdr plugin install lmilojevicc/herdr-splits.nvim`
-- plus the matching [[keys.command]] entries in ~/.config/herdr/config.toml.
local splits = function(fn)
	return function()
		require("herdr-splits")[fn]()
	end
end

return {
	"lmilojevicc/herdr-splits.nvim",
	cond = vim.env.HERDR_ENV == "1",
	opts = {
		at_edge = "wrap",
		ignored_filetypes = {
			"snacks_dashboard",
			"snacks_picker_list",
			"snacks_terminal",
			"trouble",
			"qf",
		},
	},
	-- Mapped for terminal buffers as well, so leaving an embedded terminal
	-- reaches the neighbouring herdr pane instead of stopping at Neovim's edge.
	keys = {
		{ "<C-h>", splits("move_cursor_left"), mode = { "n", "t" }, desc = "Go to Left Window/Pane" },
		{ "<C-j>", splits("move_cursor_down"), mode = { "n", "t" }, desc = "Go to Lower Window/Pane" },
		{ "<C-k>", splits("move_cursor_up"), mode = { "n", "t" }, desc = "Go to Upper Window/Pane" },
		{ "<C-l>", splits("move_cursor_right"), mode = { "n", "t" }, desc = "Go to Right Window/Pane" },
		-- <C-w>hjkl cross into herdr panes too. Normal mode only: in a terminal
		-- <C-w> is the shell's word delete.
		{ "<C-w>h", splits("move_cursor_left"), desc = "Go to Left Window/Pane" },
		{ "<C-w>j", splits("move_cursor_down"), desc = "Go to Lower Window/Pane" },
		{ "<C-w>k", splits("move_cursor_up"), desc = "Go to Upper Window/Pane" },
		{ "<C-w>l", splits("move_cursor_right"), desc = "Go to Right Window/Pane" },
		{ "<M-h>", splits("resize_left"), mode = { "n", "t" }, desc = "Resize Left" },
		{ "<M-j>", splits("resize_down"), mode = { "n", "t" }, desc = "Resize Down" },
		{ "<M-k>", splits("resize_up"), mode = { "n", "t" }, desc = "Resize Up" },
		{ "<M-l>", splits("resize_right"), mode = { "n", "t" }, desc = "Resize Right" },
	},
}
