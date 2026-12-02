vim.g.completion_trigger_character = "."
local map = vim.keymap.set

-- Close tab
map("n", "<leader>q", "<cmd>tabclose<cr>", { desc = "Close Tab" })

-- Swap :, ;
map("n", ";", ":")
map("n", ":", ";")

-- Move to window using the <ctrl> hjkl keys.
-- Inside herdr these keys belong to herdr-splits.nvim, which crosses the pane
-- boundary as well. This file runs after lazy.setup(), so defining them here
-- unconditionally would shadow that plugin's lazy-loading keys.
if vim.env.HERDR_ENV ~= "1" then
	map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window", remap = true })
	map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window", remap = true })
	map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window", remap = true })
	map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window", remap = true })
end

-- Follow Claude's edits in this Neovim (config/agent_follow.lua)
map("n", "<leader>ta", function()
	require("config.agent_follow").toggle()
end, { desc = "Toggle: follow agent edits" })

-- Resize window with <C-w>+ - < >, then keep pressing + - < > without the
-- prefix. Any other key leaves the mode and is processed as usual.
local resize_cmds = {
	["+"] = "resize +2",
	["-"] = "resize -2",
	[">"] = "vertical resize +4",
	["<"] = "vertical resize -4",
}
for key, cmd in pairs(resize_cmds) do
	map("n", "<C-w>" .. key, function()
		for _ = 1, vim.v.count1 do
			vim.cmd(cmd)
		end
		while true do
			vim.cmd.redraw()
			local ok, c = pcall(vim.fn.getcharstr)
			if not ok or not resize_cmds[c] then
				if ok and c ~= "\27" then
					vim.api.nvim_feedkeys(c, "m", false)
				end
				return
			end
			vim.cmd(resize_cmds[c])
		end
	end, { desc = "Resize Window (repeatable)" })
end

-- jj, JJ, jk, JK => <Esc>
map("i", "jj", "<Esc>")
map("i", "JJ", "<Esc>")
map("i", "jk", "<Esc>")
map("i", "JK", "<Esc>")

-- disable key
map({ "n", "v" }, "s", "<Nop>")
map({ "n", "v" }, "S", "<Nop>")
map("n", "gh", "<Nop>")
map("n", "gj", "<Nop>")
map("n", "gk", "<Nop>")
map("n", "gl", "<Nop>")

map("n", "gH", "H")
map("n", "gM", "M")
map("n", "gL", "L")

map("n", "H", "<cmd>bprev<cr>")
map("n", "L", "<cmd>bnext<cr>")

-- Auto indent
map("n", "i", function()
	return vim.fn.len(vim.fn.getline(".")) ~= 0 and "i" or '"_cc'
end, { expr = true, silent = true })
map("n", "A", function()
	return vim.fn.len(vim.fn.getline(".")) ~= 0 and "A" or '"_cc'
end, { expr = true, silent = true })

-- Split window
map("n", "ss", "<cmd>split<cr>")
map("n", "sv", "<cmd>vsplit<cr>")

-- Terminal mappings
map("t", "<esc><esc>", "<c-\\><c-n>")
-- Same guard as above: herdr-splits.nvim maps these in terminal mode too, so
-- that leaving an embedded terminal reaches the neighbouring herdr pane.
if vim.env.HERDR_ENV ~= "1" then
	map("t", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to Left Window" })
	map("t", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to Lower Window" })
	map("t", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to Upper Window" })
	map("t", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to Right Window" })
end
map("t", "<C-/>", "<cmd>close<cr>", { desc = "Hide Terminal" })
map("t", "<c-_>", "<cmd>close<cr>", { desc = "which_key_ignore" })

-- delete w/o yank
map({ "n", "v" }, "x", '"_x')
map({ "n", "v" }, "X", '"_d$')

-- quickfix cclose => <leader>x
map({ "n", "v" }, "<leader>x", vim.cmd.cclose)
-- redo <C-r> => U
map("n", "U", "<C-r>")
-- matching bracket % => M
map("n", "M", "%")
-- keep cursor position after yank in v
map("x", "y", "mzy`z")

-- indent in v
map("x", "<", "<gv")
map("x", ">", ">gv")

-- a operator => 2i
-- @see https://zenn.dev/vim_jp/articles/2024-06-05-vim-middle-class-features
for _, quote in ipairs({ '"', "'", "`" }) do
	vim.keymap.set({ "x", "o" }, "a" .. quote, "2i" .. quote)
end
