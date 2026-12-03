-- nvim-lspconfig の既定は json と jsonc だけを受け持つ。renovate.json5 などで、
-- `$schema` による補完と検証を使うために json5 を足す。
-- jsonls は json5 の構文（引用符のないキー、単引用符）を解釈しないので、json5 ではその構文の診断が出ることがある。

---@type vim.lsp.Config
return {
	filetypes = { "json", "jsonc", "json5" },
}
