-- neotest の consumer。カーソル位置のテストの出力を、枠付きの float に読みやすくして出す。
-- neotest 標準の output はターミナルバッファに流し込むだけなので、
--   - ウィンドウ幅で強制的に折り返され、パスが途中で切れる
--   - 絶対パスが長く、自分のコードのフレームが標準ライブラリのフレームに埋もれる
--   - 開いたあとに加工もジャンプもできない
-- という問題がある。ここでは結果ファイルを普通のバッファに読み込み、
-- パスを短くし、標準ライブラリのフレームを薄くし、<CR> で該当行へ飛べるようにする。
-- 使い方: require("neotest").pretty_output.open()
local nio = require("nio")

local namespace = vim.api.nvim_create_namespace("neotest-pretty-output")

local STATUS_TITLE = {
	passed = { "✓ ", "NeotestPassed" },
	failed = { "✗ ", "NeotestFailed" },
	skipped = { "⊘ ", "NeotestSkipped" },
}

--- `go env GOROOT` を一度だけ引く。Go が無ければ nil
local goroot
local function get_goroot()
	if goroot == nil then
		local ok, res = pcall(function()
			return vim.system({ "go", "env", "GOROOT" }, { text = true }):wait()
		end)
		goroot = (ok and res.code == 0) and vim.trim(res.stdout) or false
	end
	return goroot or nil
end

--- @param path string
--- @param prefix string?
--- @param replacement string
local function replace_prefix(path, prefix, replacement)
	if prefix and prefix ~= "" and vim.startswith(path, prefix) then
		return replacement .. path:sub(#prefix + 1)
	end
	return path
end

--- 1 行を読みやすく整える。パスはプロジェクト相対（gf / <CR> で開ける）にする
--- @param line string
local function tidy(line)
	line = line:gsub("\27%[[%d;]*m", "") -- ANSI 色
	line = line:gsub(" %+0x%x+$", "") -- スタックフレームのオフセット
	line = line:gsub("%({?0x[%x, %?x{}]*%)", "(…)") -- 引数のポインタ値 (0xc000…?, 0x1027…)
	local cwd = vim.fn.getcwd() .. "/"
	line = line:gsub("([%w%._%-~/]+%.go)", function(path)
		path = replace_prefix(path, cwd, "")
		path = replace_prefix(path, get_goroot() and (get_goroot() .. "/") or nil, "$GOROOT/")
		path = replace_prefix(path, vim.env.HOME, "~")
		return path
	end)
	return line
end

--- 行ごとのハイライト。上にあるものほど優先
local RULES = {
	{ "^%s*%-%-%- FAIL", "DiagnosticError" },
	{ "^FAIL", "DiagnosticError" },
	{ "^panic:", "DiagnosticError" },
	{ "^%s*%-%-%- PASS", "DiagnosticOk" },
	{ "^ok%s", "DiagnosticOk" },
	{ "^%s*%-%-%- SKIP", "DiagnosticWarn" },
	{ "^=== ", "Comment" },
	{ "^goroutine ", "Comment" },
	{ "^%s*%$GOROOT/", "Comment" },
	{ "^%s*~/", "Comment" }, -- モジュールキャッシュなど、プロジェクト外のフレーム
}

--- @param bufnr integer
--- @param lines string[]
local function highlight(bufnr, lines)
	for i, line in ipairs(lines) do
		local row = i - 1
		for _, rule in ipairs(RULES) do
			if line:find(rule[1]) then
				vim.api.nvim_buf_set_extmark(bufnr, namespace, row, 0, { line_hl_group = rule[2] })
				-- スタックフレームは「関数名」「パス」の 2 行組なので、関数名の行も薄くする
				if rule[2] == "Comment" and line:find("^%s") and row > 0 then
					vim.api.nvim_buf_set_extmark(bufnr, namespace, row - 1, 0, { line_hl_group = "Comment" })
				end
				break
			end
		end
		-- プロジェクト内のパス（相対パス）は下線で目立たせる。<CR> で飛べる目印
		local s, e = line:find("[%w%._%-/]+%.go:%d+")
		if s and not line:sub(s, s):find("[~%$]") and not line:find("^%s*[~%$]") then
			vim.api.nvim_buf_set_extmark(bufnr, namespace, row, s - 1, {
				end_col = e,
				hl_group = "Underlined",
				priority = 200,
			})
		end
	end
end

--- カーソル行の file.go:123 を開く
local function jump_to_location()
	local file, lnum = vim.api.nvim_get_current_line():match("([%w%._%-~/%$]+%.go):(%d+)")
	if not file then
		return
	end
	file = file:gsub("^%$GOROOT", get_goroot() or "$GOROOT")
	vim.cmd.close()
	vim.cmd.edit(vim.fn.fnameescape(vim.fn.expand(file)))
	vim.api.nvim_win_set_cursor(0, { tonumber(lnum), 0 })
	vim.cmd("normal! zz")
end

--- @param title_chunks table
--- @param lines string[]
local function open_float(title_chunks, lines)
	local bufnr = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	vim.bo[bufnr].modifiable = false
	vim.bo[bufnr].bufhidden = "wipe"
	vim.bo[bufnr].filetype = "neotest-output"
	highlight(bufnr, lines)

	local max_width = math.floor(vim.o.columns * 0.85)
	local max_height = math.floor(vim.o.lines * 0.8)
	local width = 60
	for _, line in ipairs(lines) do
		width = math.max(width, vim.fn.strdisplaywidth(line) + 2)
	end
	width = math.min(width, max_width)
	local height = math.max(1, math.min(#lines, max_height))

	local win = vim.api.nvim_open_win(bufnr, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2) - 1,
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		border = "rounded",
		title = title_chunks,
		title_pos = "center",
		footer = { { " q: close  <CR>: jump to file:line ", "Comment" } },
		footer_pos = "right",
	})
	vim.wo[win].wrap = true
	vim.wo[win].linebreak = true
	vim.wo[win].breakindent = true
	vim.wo[win].cursorline = true

	-- ftplugin/neotest-output.lua の q / <Esc> に加えて <CR> を足す
	vim.keymap.set("n", "<CR>", jump_to_location, { buffer = bufnr, silent = true, desc = "Jump to file:line" })
	-- 枠の外に出たら閉じる（標準の output と同じ auto_close の挙動）
	vim.api.nvim_create_autocmd("WinLeave", {
		buffer = bufnr,
		once = true,
		callback = function()
			pcall(vim.api.nvim_win_close, win, true)
		end,
	})
end

return function(client)
	--- カーソル位置のテスト（結果がなければ親）の結果を探す
	--- @return neotest.Result?, table?
	local function find_result(file_path, row)
		local node, adapter_id = client:get_nearest(file_path, row, {})
		if not node then
			return
		end
		local results = client:get_results(adapter_id)
		while node do
			local pos = node:data()
			if results[pos.id] and results[pos.id].output then
				return results[pos.id], pos
			end
			node = node:parent()
		end
	end

	local M = {}

	function M.open()
		local file_path = vim.fn.expand("%:p")
		local row = vim.api.nvim_win_get_cursor(0)[1] - 1
		nio.run(function()
			local result, pos = find_result(file_path, row)
			vim.schedule(function()
				if not result then
					vim.notify("このテストの実行結果はまだありません（<leader>nn で実行）", vim.log.levels.INFO)
					return
				end
				local f = io.open(result.output, "r")
				if not f then
					vim.notify("出力ファイルを開けません: " .. result.output, vim.log.levels.WARN)
					return
				end
				local raw = f:read("*a")
				f:close()

				local lines = {}
				for _, line in ipairs(vim.split(raw, "\r?\n")) do
					table.insert(lines, tidy(line))
				end
				while #lines > 0 and lines[#lines] == "" do
					table.remove(lines)
				end

				local icon = STATUS_TITLE[result.status] or { "", "Title" }
				-- サブテスト名は neotest-golang が "..." で囲んで持っている
				local name = pos.name:gsub('^"(.*)"$', "%1")
				open_float({ { " " .. icon[1], icon[2] }, { name .. " ", "Title" } }, lines)
			end)
		end)
	end

	return M
end
