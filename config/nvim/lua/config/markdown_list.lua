-- Markdown の箇条書きの継続と、チェックボックスの切り替え。
--
-- <CR> は blink.cmp が InsertEnter のたびにバッファローカルの mapping で上書きするので、
-- ftplugin では張れない。blink の <CR>（lua/plugin/blink/init.lua）が確定できなかったときに
-- cr() を呼び、継続しなかったときだけ mini.pairs の <CR> に落とす。
local M = {}

---@class MarkdownListItem
---@field indent string
---@field bullet string? "-" / "*" / "+"
---@field number integer? 番号付きリストの番号
---@field delim string? 番号付きリストの区切り（"." / ")"）
---@field checkbox string? "[ ]" / "[x]"
---@field body string 記号とチェックボックスより後ろの本文

---@param line string
---@return MarkdownListItem?
local function parse(line)
	local item, rest
	local indent, bullet, after_bullet = line:match("^(%s*)([-*+])%s+(.*)$")
	if indent then
		item = { indent = indent, bullet = bullet }
		rest = after_bullet
	else
		local num, delim, after_num
		indent, num, delim, after_num = line:match("^(%s*)(%d+)([.)])%s+(.*)$")
		if not indent then
			return nil
		end
		item = { indent = indent, number = tonumber(num), delim = delim }
		rest = after_num
	end

	local box, body = rest:match("^(%[[ xX]%])%s+(.*)$")
	if not box then
		box = rest:match("^(%[[ xX]%])$")
		body = ""
	end
	item.checkbox = box
	item.body = box and body or rest
	return item
end

-- 次の項目の先頭（インデントは autoindent が付けるので含めない）。
-- チェックボックスの項目の後には、未チェックのチェックボックスを続ける
---@param item MarkdownListItem
---@param step integer 番号付きリストで番号をいくつ進めるか
local function marker_for_next(item, step)
	local marker = item.number and (item.number + step) .. item.delim or item.bullet
	return marker .. " " .. (item.checkbox and "[ ] " or "")
end

--- Continues the list item under the cursor; returns false when the line is not one.
---@return boolean
function M.cr()
	if vim.bo.filetype ~= "markdown" then
		return false
	end

	local line = vim.api.nvim_get_current_line()
	local item = parse(line)
	local col = vim.api.nvim_win_get_cursor(0)[2]
	-- 記号の手前で押したときは、ただの改行にする
	if not item or col < #line - #item.body then
		return false
	end

	-- blink は expr mapping の中でこれを呼ぶ（textlock）ので、バッファは直接書き換えずキーで編集する。
	-- noremap で送るので mini.pairs の [ は発火しない。先行入力（マクロや速いタイプ）より前に
	-- 処理されるよう、先頭に差し込む
	local keys
	if item.body == "" then
		-- 空の項目で押したら、記号ごと行を空にして箇条書きを抜ける
		keys = vim.keycode("<C-o>0<C-o>D")
	else
		-- 素の改行で行を割り（後ろの文字は新しい行へ移り、インデントは autoindent が付ける）、記号を打つ
		keys = "\r" .. marker_for_next(item, 1)
	end
	vim.api.nvim_feedkeys(keys, "ni", false)
	return true
end

--- Keys for o / O: opens the next list item, or behaves as plain o / O elsewhere.
---@param below boolean
---@return string
function M.open(below)
	local key = below and "o" or "O"
	local item = parse(vim.api.nvim_get_current_line())
	if not item then
		return (vim.v.count > 0 and vim.v.count or "") .. key
	end

	-- 上に開いたときは、その位置に入る番号なので進めない
	return key .. marker_for_next(item, below and 1 or 0)
end

--- Toggles the checkbox of each list item in the range; adds one to items without it.
---@param first integer
---@param last integer
function M.toggle(first, last)
	local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)

	for i, line in ipairs(lines) do
		local item = parse(line)
		if item then
			if item.checkbox == "[ ]" then
				lines[i] = line:gsub("^(%s*%S+%s+)%[ %]", "%1[x]", 1)
			elseif item.checkbox then
				lines[i] = line:gsub("^(%s*%S+%s+)%[[xX]%]", "%1[ ]", 1)
			else
				lines[i] = line:gsub("^(%s*%S+%s+)", "%1[ ] ", 1)
			end
		end
	end

	vim.api.nvim_buf_set_lines(0, first - 1, last, false, lines)
end

return M
