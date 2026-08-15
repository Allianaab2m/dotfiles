return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	opts = {
    formatters = {
      moon_fmt = {
        command = "moon",
        args = { "fmt", "$FILENAME"},
        stdin = false
      }
    },
		formatters_by_ft = {
			lua = { "stylua" },
			javascript = { "biome", "prettier", stop_after_first = true },
			typescript = { "biome", "prettier", stop_after_first = true },
			json = { "prettier" },
			html = { "prettier" },
			css = { "prettier" },
			markdown = { "prettier" },
			sql = { "sleek" },
			gleam = { "gleam" },
			moonbit = { "moon_fmt" },
		},
		format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
	},
	init = function()
		vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
	end,
}
