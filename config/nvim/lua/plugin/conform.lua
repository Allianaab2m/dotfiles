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

-- Go は golangci-lint の設定があるリポジトリではその formatters（gofmt / goimports / golines など）で整形し，
-- コミット時の `golangci-lint fmt` と結果を揃える。gofmt には行の長さの規則が無いので，
-- 長い引数の改行などはこちらでしか入らない。設定が無いリポジトリでは goimports（gofmt と import の整理）にする
local golangci_configs = { ".golangci.yml", ".golangci.yaml", ".golangci.toml", ".golangci.json" }

---@param bufnr integer
---@return string[]
local function go(bufnr)
	if vim.fs.root(bufnr, golangci_configs) then
		return { "golangci-lint" }
	end
	return { "goimports" }
end

return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	opts = {
    formatters = {
			-- 設定ファイルは実行時のディレクトリから上に探されるので，設定のあるディレクトリで動かす
			["golangci-lint"] = {
				cwd = function(_, ctx)
					return vim.fs.root(ctx.buf, golangci_configs)
				end,
			},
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
			go = go,
		},
		---@param bufnr integer
		format_on_save = function(bufnr)
			-- Go の formatter が見つからないときは gopls の整形に落ちる。gopls はファイルを開いて最初の整形に
			-- 0.6 秒ほどかかり（手元の Go リポジトリで計測。2 回目からはほぼ 0），500ms だと最初の保存だけ打ち切られる
			if vim.bo[bufnr].filetype == "go" then
				return { timeout_ms = 3000, lsp_format = "fallback" }
			end
			return { timeout_ms = 500, lsp_format = "fallback" }
		end,
	},
	init = function()
		vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
	end,
}
