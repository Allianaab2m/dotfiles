-- winbar: git root からのパス + navic のシンボル
--   management-api › test › application ›  list_applications_test.go › 󰊕 TestListApplications

local M = {}

local SEPARATOR = " › "

-- バッファ名ごとの表示用パス。winbar は再描画のたびに評価されるので、git root の探索は 1 回にする
local cache = {} ---@type table<string, string>

--- @param name string
--- @return string
local function relative_path(name)
	if cache[name] then
		return cache[name]
	end

	local root = vim.fs.root(name, ".git")
	local rel = root and vim.fs.relpath(root, name) or vim.fn.fnamemodify(name, ":~:.")
	cache[name] = rel
	return rel
end

--- @param s string
--- @return string
local function escape(s)
	return (s:gsub("%%", "%%%%"))
end

--- @return string
function M.render()
	local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
	local buf = vim.api.nvim_win_get_buf(win)
	local name = vim.api.nvim_buf_get_name(buf)
	if name == "" then
		return ""
	end

	local parts = vim.split(relative_path(name), "/", { plain = true })
	local filename = table.remove(parts)

	local items = {}
	for _, dir in ipairs(parts) do
		table.insert(items, "%#Comment#" .. escape(dir))
	end

	local ok, devicons = pcall(require, "nvim-web-devicons")
	local icon, icon_hl
	if ok then
		icon, icon_hl = devicons.get_icon(filename, nil, { default = true })
	end
	local file = (icon and ("%#" .. (icon_hl or "WinBar") .. "#" .. icon .. " ") or "") .. "%#WinBar#" .. escape(filename)
	if vim.bo[buf].modified then
		file = file .. " %#WarningMsg#●"
	end
	table.insert(items, file)

	local result = table.concat(items, "%#Comment#" .. SEPARATOR)

	-- navic をここで require しない（LSP の無いバッファで遅延ロードが崩れる）。読み込み済みのときだけ足す
	if package.loaded["nvim-navic"] then
		local navic = require("nvim-navic")
		if navic.is_available(buf) then
			local location = navic.get_location({}, buf)
			if location ~= "" then
				result = result .. "%#Comment#" .. SEPARATOR .. location
			end
		end
	end

	return result
end

-- ファイル名を変えたとき（:saveas、oil でのリネーム等）に古いパスを出さない
vim.api.nvim_create_autocmd("BufFilePost", {
	group = vim.api.nvim_create_augroup("winbar-path-cache", { clear = true }),
	callback = function()
		cache = {}
		vim.cmd.redrawstatus({ bang = true })
	end,
})

return M
