-- nvim-lspconfig の既定は package.json に @biomejs/biome があるだけでも起動する。
-- oxfmt / oxlint へ移行済みで依存だけ残っているリポジトリで
-- biome の診断や保存時の fixAll が走らないよう、biome.json / biome.jsonc があるときだけ起動する
---@type vim.lsp.Config
return {
	root_dir = function(bufnr, on_dir)
		local config = vim.fs.find({ "biome.json", "biome.jsonc" }, {
			path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
			upward = true,
			type = "file",
			limit = 1,
		})[1]
		if config then
			on_dir(vim.fs.dirname(config))
		end
	end,
}
