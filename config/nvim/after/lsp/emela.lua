return {
	cmd = { "/Users/alliana/.emela/bin/emela", "lsp" },
	filetypes = { "emela" },
	root_markers = { "Pome.toml", ".git" },
	on_attach = function(client, bufnr)
		if client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end
	end,
}
