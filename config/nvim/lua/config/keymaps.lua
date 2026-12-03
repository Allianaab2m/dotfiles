vim.g.completion_trigger_character = "."
local map = vim.keymap.set

-- Close tab
map("n", "<leader>q", "<cmd>tabclose<cr>", { desc = "Close Tab" })

-- Swap :, ;
map("n", ";", ":", { desc = "Command Line" })
map("n", ":", ";", { desc = "Repeat Last f/t" })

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
map("i", "jj", "<Esc>", { desc = "which_key_ignore" })
map("i", "JJ", "<Esc>", { desc = "which_key_ignore" })
map("i", "jk", "<Esc>", { desc = "which_key_ignore" })
map("i", "JK", "<Esc>", { desc = "which_key_ignore" })

-- disable key
map({ "n", "x" }, "s", "<Nop>", { desc = "which_key_ignore" })
map({ "n", "x" }, "S", "<Nop>", { desc = "which_key_ignore" })
map("n", "gh", "<Nop>", { desc = "which_key_ignore" })
map("n", "gj", "<Nop>", { desc = "which_key_ignore" })
map("n", "gk", "<Nop>", { desc = "which_key_ignore" })
map("n", "gl", "<Nop>", { desc = "which_key_ignore" })

map("n", "gH", "H", { desc = "Go to Top of Window" })
map("n", "gM", "M", { desc = "Go to Middle of Window" })
map("n", "gL", "L", { desc = "Go to Bottom of Window" })

-- gf on a URL opens it with the system handler; anything else is a plain gf.
-- <cfile> stops at ? and &, so the URL is cut out of the line by hand instead.
map("n", "gf", function()
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1
	local init = 1
	while true do
		local s, e = line:find("https?://[^%s\"'`<>()%[%]{}]+", init)
		if not s then
			return "gf"
		end
		local url = line:sub(s, e):gsub("[.,;:!?]+$", "")
		if col >= s and col < s + #url then
			vim.schedule(function()
				local _, err = vim.ui.open(url)
				if err then
					vim.notify(err, vim.log.levels.ERROR)
				end
			end)
			return ""
		end
		init = e + 1
	end
end, { expr = true, desc = "Go to File or Open URL" })

map("n", "H", "<cmd>bprev<cr>", { desc = "Previous Buffer" })
map("n", "L", "<cmd>bnext<cr>", { desc = "Next Buffer" })

-- Auto indent
map("n", "i", function()
    return vim.fn.len(vim.fn.getline(".")) ~= 0 and "i" or '"_cc'
end, { expr = true, silent = true, desc = "Insert (Auto Indent on Blank Line)" })
map("n", "A", function()
    return vim.fn.len(vim.fn.getline(".")) ~= 0 and "A" or '"_cc'
end, { expr = true, silent = true, desc = "Append (Auto Indent on Blank Line)" })

-- Split window
map("n", "ss", "<cmd>split<cr>", { desc = "Split Window Below" })
map("n", "sv", "<cmd>vsplit<cr>", { desc = "Split Window Right" })

-- Terminal mappings
map("t", "<esc><esc>", "<c-\\><c-n>", { desc = "Exit Terminal Mode" })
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
map({ "n", "x" }, "x", '"_x', { desc = "Delete Char (No Yank)" })
map({ "n", "x" }, "X", '"_d$', { desc = "Delete to End of Line (No Yank)" })

-- quickfix cclose => <leader>x
map({ "n", "x" }, "<leader>x", vim.cmd.cclose, { desc = "Close Quickfix" })
-- follow Claude Code's edits (lua/config/agent_follow.lua)
map("n", "<leader>ta", function()
	require("config.agent_follow").toggle()
end, { desc = "Toggle Agent Follow" })
-- redo <C-r> => U
map("n", "U", "<C-r>", { desc = "Redo" })
-- matching bracket % => M
map("n", "M", "%", { desc = "Go to Matching Bracket" })
-- keep cursor position after yank in v
map("x", "y", "mzy`z", { desc = "Yank (Keep Cursor Position)" })

-- indent in v
map("x", "<", "<gv", { desc = "Indent Left (Keep Selection)" })
map("x", ">", ">gv", { desc = "Indent Right (Keep Selection)" })

-- a operator => 2i
-- @see https://zenn.dev/vim_jp/articles/2024-06-05-vim-middle-class-features
for _, quote in ipairs({ '"', "'", "`" }) do
    vim.keymap.set({ "x", "o" }, "a" .. quote, "2i" .. quote, { desc = "Around " .. quote .. " (Inner x2)" })
end
