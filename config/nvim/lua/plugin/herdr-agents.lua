-- Claude Code runs in a herdr sibling pane, but keeps claudecode.nvim's IDE
-- connection to this Neovim (selection, diagnostics, file mentions, diff
-- review). The bridge matches panes by IDE port, not by geometry.
return {
	"ctbaum/herdr-agents.nvim",
	cond = vim.env.HERDR_ENV == "1",
	dependencies = {
		{ "coder/claudecode.nvim", dependencies = { "folke/snacks.nvim" } },
	},
	-- A function, so config.herdr is only required once the plugin loads.
	-- The env makes the Claude pane treat this Neovim as its editor and lets
	-- the PostToolUse hook (config/bin/claude-nvim-follow) and nvim-review find
	-- this instance through $NVIM_OPEN_SOCK.
	opts = function()
		return {
			claude = { enabled = true, opts = { env = require("config.herdr").env() } },
			-- Flip to true once codex.nvim is wanted here as well.
			codex = { enabled = false },
			pi = { enabled = false },
		}
	end,
	keys = {
		{
			"<leader>cc",
			function()
				require("herdr-agents").open("claude")
			end,
			desc = "Claude: open in herdr pane",
		},
		{
			"<leader>cf",
			function()
				require("herdr-agents").focus("claude")
			end,
			desc = "Claude: focus pane",
		},
		{ "<leader>cs", "<cmd>ClaudeHerdrSendSelection<cr>", mode = { "n", "x" }, desc = "Claude: send selection" },
		{ "<leader>cd", "<cmd>ClaudeHerdrSendDiagnostics<cr>", desc = "Claude: send diagnostics" },
		{
			"<leader>ci",
			function()
				vim.print(require("herdr-agents").status("claude"))
			end,
			desc = "Claude: pane/IDE status",
		},
	},
}
