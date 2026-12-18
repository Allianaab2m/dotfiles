return {
	-- install.sh は ~/.emela/bin に入れる。PATH に無いマシンでも起動できるようにフォールバックする
	cmd = { vim.fn.exepath("emela") ~= "" and vim.fn.exepath("emela") or vim.fn.expand("~/.emela/bin/emela"), "lsp" },
	filetypes = { "emela" },
	root_markers = { "Pome.toml", ".git" },
	on_attach = function(client, bufnr)
		if client:supports_method("textDocument/inlayHint") then
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
			vim.keymap.set("n", "<leader>uh", function()
				local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
				vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
			end, { buffer = bufnr, desc = "Toggle inlay hints" })
		end
	end,
}
