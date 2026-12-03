---@type vim.lsp.Config
return {
	settings = {
		gopls = {
			templateExtensions = { "tmpl" },
			semanticTokens = true,
			hints = {
				parameterNames = true,
				compositeLiteralFields = true,
				ignoredError = true,
				constantValues = true,
				functionTypeParameters = true,
				rangeVariableTypes = true,
				compositeLiteralTypes = true,
				assignVariableTypes = true,
			},
		},
	},
}
