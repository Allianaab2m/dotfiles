-- `moon-lsp` は $HOME/.moon/bin に入るが、PATH に反映されていない環境
-- (PATH 設定前に起動した端末・GUI 経由の起動など) では見つからないため、
-- PATH にあればそれを、無ければ既定のインストール先を使う。
local function moon_lsp()
	local exe = vim.fn.exepath("moon-lsp")

	if exe ~= "" then
		return exe
	end

	return vim.fn.expand("~/.moon/bin/moon-lsp")
end

return {
	cmd = { moon_lsp(), "--stdio" },
	filetypes = { "moonbit" },
	root_markers = { "moon.mod", "moon.mod.json", ".git" },
}
