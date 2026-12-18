-- 箇条書きの継続とチェックボックスの切り替え（lua/config/markdown_list.lua）。
-- <CR> での継続は blink.cmp の keymap 側で行う
local list = require("config.markdown_list")

vim.keymap.set("n", "o", function()
	return list.open(true)
end, { buffer = true, expr = true, desc = "Open Line Below (continue list)" })
vim.keymap.set("n", "O", function()
	return list.open(false)
end, { buffer = true, expr = true, desc = "Open Line Above (continue list)" })

vim.keymap.set("n", "<leader>mx", function()
	local row = vim.fn.line(".")
	list.toggle(row, row)
end, { buffer = true, desc = "Toggle Checkbox" })
vim.keymap.set("x", "<leader>mx", function()
	local first, last = vim.fn.line("v"), vim.fn.line(".")
	if first > last then
		first, last = last, first
	end
	list.toggle(first, last)
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end, { buffer = true, desc = "Toggle Checkbox" })

-- 標準の ftplugin/markdown.vim が b:undo_ftplugin を上書きするので、after/ に置いて後から足す。
-- 空の文字列に "|" から始めて足すと、先頭の "|" が :print として実行されてしまう
local undo = "silent! nunmap <buffer> o|silent! nunmap <buffer> O"
	.. "|silent! nunmap <buffer> <leader>mx|silent! xunmap <buffer> <leader>mx"
local prev = vim.b.undo_ftplugin
vim.b.undo_ftplugin = (prev and prev ~= "") and (prev .. "|" .. undo) or undo
