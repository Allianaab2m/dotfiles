vim.treesitter.start()

-- intellij-server attaches as a regular LSP client (intellij-lsp.nvim starts it
-- with vim.lsp.start under the name "intellij"), so the shared keys from
-- lua/plugin/lspconfig.lua already apply here: K, cr, ca, gd, gD, gr, gI, gt.
-- Quick fixes and intentions go through ca as well.
--
-- intellij-lsp.nvim's own <leader> maps are turned off (keymaps = false in
-- lua/plugin/intellij-lsp.lua) because <leader>ci belongs to herdr-agents. The
-- commands with no shared equivalent get keys here instead, under <leader>k.
-- Organize imports has no command of its own, so <leader>ko is gone.

--- @param lhs string
--- @param rhs string|function
--- @param desc string
local function map(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { buffer = 0, silent = true, desc = desc })
end

map("<leader>kf", "<cmd>IntellijLspFormat<cr>", "Format Buffer (IntelliJ)")
map("<leader>ks", "<cmd>IntellijLspSymbols<cr>", "Workspace Symbols")
map("<leader>kc", "<cmd>IntellijLspCallHierarchy incoming<cr>", "Incoming Calls")
map("<leader>kC", "<cmd>IntellijLspCallHierarchy outgoing<cr>", "Outgoing Calls")
map("<leader>kt", "<cmd>IntellijLspTypeHierarchy subtypes<cr>", "Subtypes")
map("<leader>kT", "<cmd>IntellijLspTypeHierarchy supertypes<cr>", "Supertypes")
map("<leader>ke", "<cmd>IntellijLspCompilationErrors<cr>", "Compilation Errors (loclist)")
map("<leader>kh", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, "Toggle Inlay Hints")
map("<leader>kn", "<cmd>IntellijLspFileTemplate<cr>", "New File from Template")
map("<leader>kl", "<cmd>IntellijLspLog<cr>", "Show LSP Output")
map("<leader>kr", "<cmd>IntellijLspReload<cr>", "Reload LSP Configuration")
map("<leader>kw", "<cmd>IntellijLspClearCache<cr>", "Clear Index and Restart")
