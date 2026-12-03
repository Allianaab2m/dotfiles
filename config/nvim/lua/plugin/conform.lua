-- js/ts/json の formatter はリポジトリごとに違うので、設定ファイルの有無で 1 つに決める。
-- 候補を { "oxfmt", "biome", "prettier", stop_after_first = true } と並べる書き方は使わない。
-- conform は「見つからなかった候補」ごとに WARN を notify するので（resolve_formatters）、
-- 例えば oxfmt を使わないリポジトリでは保存のたびに通知が出る。
local web_candidates = {
	{ formatter = "oxfmt", markers = { ".oxfmtrc.json", ".oxfmtrc.jsonc" } },
	{ formatter = "biome", markers = { "biome.json", "biome.jsonc" } },
}

---@param bufnr integer
---@return string[]
local function web(bufnr)
	for _, candidate in ipairs(web_candidates) do
		if vim.fs.root(bufnr, candidate.markers) then
			return { candidate.formatter }
		end
	end

	return { "prettier" }
end

-- SQL の整形規則はリポジトリの pre-commit と揃えないと保存のたびに差分が出るので、
-- Taskfile.yml で sqltools-formatter-cli を使っているリポジトリだけで有効にする。
local sqltools_url = "https://raw.githubusercontent.com/ay4toh5i/sqltools-formatter-cli/main/index.ts"

---@param bufnr integer
---@return string[]
local function sql(bufnr)
	local root = vim.fs.root(bufnr, { "Taskfile.yml" })
	if not root then
		return {}
	end

	local ok, lines = pcall(vim.fn.readfile, root .. "/Taskfile.yml")
	if ok and table.concat(lines, "\n"):find(sqltools_url, 1, true) then
		return { "sqltools" }
	end

	return {}
end

return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	opts = {
    formatters = {
      moon_fmt = {
        command = "moon",
        args = { "fmt", "$FILENAME"},
        stdin = false
      },
			-- 標準入力を読まずファイルを直接書き換える CLI なので、一時ファイル経由（stdin = false）で渡す
			sqltools = {
				command = "deno",
				args = { "run", "--allow-read", "--allow-write", sqltools_url, "--", "$FILENAME" },
				stdin = false,
			},
    },
		formatters_by_ft = {
			lua = { "stylua" },
			javascript = web,
			javascriptreact = web,
			typescript = web,
			typescriptreact = web,
			json = web,
			jsonc = web,
			html = { "prettier" },
			css = { "prettier" },
			markdown = { "prettier" },
			gleam = { "gleam" },
			moonbit = { "moon_fmt" },
			kotlin = { "ktlint" },
			proto = { "buf" },
			sql = sql,
		},
		format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
	},
	init = function()
		vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
	end,
}
