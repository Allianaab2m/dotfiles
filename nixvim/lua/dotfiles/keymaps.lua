-- 処理や条件が付くキーマップ。値だけのものは keymaps.nix にある
local map = vim.keymap.set

-- Move to window using the <ctrl> hjkl keys.
-- Inside herdr these keys belong to herdr-splits.nvim, which crosses the pane
-- boundary as well, so defining them here unconditionally would shadow it.
if vim.env.HERDR_ENV ~= "1" then
	map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window", remap = true })
	map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window", remap = true })
	map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window", remap = true })
	map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window", remap = true })
end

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

-- Auto indent
map("n", "i", function()
    return vim.fn.len(vim.fn.getline(".")) ~= 0 and "i" or '"_cc'
end, { expr = true, silent = true, desc = "Insert (Auto Indent on Blank Line)" })
map("n", "A", function()
    return vim.fn.len(vim.fn.getline(".")) ~= 0 and "A" or '"_cc'
end, { expr = true, silent = true, desc = "Append (Auto Indent on Blank Line)" })

-- Same guard as above: herdr-splits.nvim maps these in terminal mode too, so
-- that leaving an embedded terminal reaches the neighbouring herdr pane.
if vim.env.HERDR_ENV ~= "1" then
	map("t", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to Left Window" })
	map("t", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to Lower Window" })
	map("t", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to Upper Window" })
	map("t", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to Right Window" })
end
