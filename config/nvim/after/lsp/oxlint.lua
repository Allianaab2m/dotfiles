-- oxc の language server は nvim-lspconfig の既定 cmd が指す `oxc_language_server` として
-- npm 配布されていない。oxlint CLI に `--lsp` として内蔵されているので、そちらを起動する。
-- 既定のままだと実行ファイルが無く、oxlint を使うリポジトリで診断が黙って 0 件になる。
--
-- バイナリは PATH ではなく必ずプロジェクト内のものを使う。oxlint を package.json で
-- pin しているリポジトリでは、CLI が古いと `.oxlintrc.json` のパース自体が失敗する
-- （新しいルール名を知らない oxlint は "Rule 'xxx' not found in plugin 'react'" で全部落ちる）。
-- worktree ごとに node_modules が別なので、解決は起動のたびに root_dir 起点で行う。

---@param root string
---@return string?
local function find_oxlint(root)
	-- `/.` を足すことで root 自身が最初の候補になる（vim.fs.parents は親から列挙する）。
	for dir in vim.fs.parents(root .. "/.") do
		local bin = dir .. "/node_modules/.bin/oxlint"

		if vim.fn.executable(bin) == 1 then
			return bin
		end
	end
end

---@type vim.lsp.Config
return {
	root_dir = function(bufnr, on_dir)
		local root = vim.fs.root(bufnr, { ".oxlintrc.json", ".oxlintrc.jsonc" })

		-- pnpm install 前の worktree にはバイナリが無い。on_dir を呼ばなければ
		-- クライアントは起動せず、「サーバが即死した」通知がバッファごとに出るのを避けられる。
		if not root or not find_oxlint(root) then
			return
		end

		on_dir(root)
	end,

	cmd = function(dispatchers, config)
		local root = assert(config.root_dir)

		-- oxlint は cwd 基準で .oxlintrc.json と tsconfig.json を探索するので root_dir で起動する。
		-- 型情報を要するルール（strict-boolean-expressions 等）の有効化は
		-- リポジトリ側の `options.typeAware` が持つので、ここでは指定しない。
		return vim.lsp.rpc.start({ assert(find_oxlint(root)), "--lsp" }, dispatchers, { cwd = root })
	end,
}
