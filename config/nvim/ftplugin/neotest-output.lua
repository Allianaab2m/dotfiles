-- neotest の出力 float（<leader>no）。閉じるキーが何も無いので足す
for _, lhs in ipairs({ "q", "<Esc>" }) do
	vim.keymap.set("n", lhs, "<cmd>close<cr>", { buffer = 0, silent = true, nowait = true, desc = "Close Output" })
end
