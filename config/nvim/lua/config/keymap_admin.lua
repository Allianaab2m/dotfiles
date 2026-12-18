-- キーマップを見直すための画面（:Keymaps）。
--
--   :Keymaps            自分の設定（stdpath("config") 以下）で定義したキーマップ
--   :Keymaps conflicts  そのうち，押したあと timeoutlen だけ待たされるもの
--   :Keymaps all        プラグインや Neovim 既定のものも含めて全部
--
-- 「待たされる」のは，あるキー（例 <leader>f）が別のキー（例 <leader>ff）の先頭と同じとき。
-- Neovim は続きが来るかを timeoutlen（既定 1000ms）待ってから短いほうを実行する。
-- そういうキーには ⚠ を付けて一覧の上に並べる。
--
-- picker の操作
--   <CR>   定義元を開く
--   <A-r>  キーを変える。定義元のファイルの文字列を書き換え，:restart で反映するか聞く
--
-- 定義元は nvim_get_keymap からは分からない（Lua で定義すると sid が init.lua，行が 0 になる）ので，
-- 設定ファイルを走査し，キーマップを定義していそうな行にある同じ文字列（"<leader>f" など）を探す。

local M = {}

local config_root = vim.fn.resolve(vim.fn.stdpath("config"))
local modes = { "n", "x", "o", "i", "t" }

---@param lhs string nvim_get_keymap の lhs（leader は展開済み）
---@return string 設定ファイルに書く形（<leader>f など）
local function to_source_form(lhs)
	local leader = vim.g.mapleader or "\\"
	if leader ~= "" and vim.startswith(lhs, leader) then
		return "<leader>" .. vim.fn.keytrans(lhs:sub(#leader + 1))
	end
	return vim.fn.keytrans(lhs)
end

-- 設定ファイル中の「キーマップを定義していそうな文字列」の位置を集める。
-- 対象は vim.keymap.set のある行の文字列と，lazy.nvim / which-key の { "<lhs>", ... } のように
-- テーブルの先頭に置いた文字列。小文字にしたものをキーにする（<C-h> と <c-h> を同じに扱う）
---@return table<string, {file: string, lnum: integer, col: integer, literal: string}[]>
local function index_sources()
	local index = {}
	local files = vim.fs.find(function(name)
		return name:match("%.lua$")
	end, { path = config_root, type = "file", limit = math.huge })
	for _, file in ipairs(files) do
		local ok, lines = pcall(vim.fn.readfile, file)
		lines = ok and lines or {}
		for lnum, line in ipairs(lines) do
			-- which-key のグループ名（{ "<leader>f", group = "Find" }）はキーマップではない
			if line:find("group%s*=") then
				goto continue
			end
			local is_set = line:find("keymap.set", 1, true) or line:find("map(", 1, true)
			for start, quote, literal in line:gmatch("()([\"'])(.-)%2") do
				local before = line:sub(1, start - 1)
				-- {\n "<leader>f", のように { の次の行に書いたものも，テーブルの先頭として扱う
				local first_in_table = before:match("{%s*$")
					or (before:match("^%s*$") and (lines[lnum - 1] or ""):match("{%s*$"))
				if literal ~= "" and (is_set or first_in_table) then
					local key = literal:lower()
					index[key] = index[key] or {}
					table.insert(index[key], { file = file, lnum = lnum, col = start - 1, literal = literal })
				end
			end
			::continue::
		end
	end
	return index
end

-- 同じ文字列が複数あるときは，近くに desc がある行を選ぶ
---@return {file: string, lnum: integer, col: integer, literal: string}?, integer
local function find_source(index, map)
	local candidates = index[to_source_form(map.lhs):lower()] or {}
	if #candidates <= 1 or not map.desc then
		return candidates[1], #candidates
	end
	for _, candidate in ipairs(candidates) do
		local lines = vim.fn.readfile(candidate.file, "", candidate.lnum + 15)
		for i = candidate.lnum, #lines do
			if lines[i]:find(map.desc, 1, true) then
				return candidate, #candidates
			end
		end
	end
	return candidates[1], #candidates
end

---@param bufnr integer
---@return table<string, table[]> モードごとのキーマップ（バッファローカルも含む）
local function collect_maps(bufnr)
	local by_mode = {}
	for _, mode in ipairs(modes) do
		local maps = {}
		for _, list in ipairs({ vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(bufnr, mode) }) do
			for _, map in ipairs(list) do
				if not map.lhs:find("<Plug>", 1, true) and not map.lhs:find("<SNR>", 1, true) then
					map.mode = mode
					table.insert(maps, map)
				end
			end
		end
		by_mode[mode] = maps
	end
	return by_mode
end

-- map を押したとき，続きを待つ原因になるキー（map.lhs で始まる，より長いキー）
---@return string[]
local function waiting_on(maps, map)
	-- <Nop> はキーを無効にするだけ（例: s を分割の前置きにする）なので，待たされても困らない
	if map.nowait == 1 or (map.rhs or "") == "" and not map.callback then
		return {}
	end
	local longer = {}
	for _, other in ipairs(maps) do
		if #other.lhs > #map.lhs and vim.startswith(other.lhs, map.lhs) then
			table.insert(longer, to_source_form(other.lhs))
		end
	end
	table.sort(longer)
	return vim.fn.uniq(longer)
end

---@param filter "own"|"conflicts"|"all"
---@param bufnr integer
local function build_items(filter, bufnr)
	local index = index_sources()
	local items = {}
	local by_mode = collect_maps(bufnr)
	for _, mode in ipairs(modes) do
		local maps = by_mode[mode]
		for _, map in ipairs(maps) do
			local source, count = find_source(index, map)
			local waits = waiting_on(maps, map)
			local keep = filter == "all" or (source and (filter == "own" or #waits > 0))
			if keep then
				local lhs = to_source_form(map.lhs)
				local item = {
					text = table.concat({ mode, lhs, map.desc or "", #waits > 0 and "⚠" or "" }, " "),
					mode = mode,
					lhs = lhs,
					desc = map.desc or map.rhs or "",
					buffer = map.buffer ~= 0,
					waits = waits,
					source = source,
					sources = count,
				}
				if source then
					item.file = source.file
					item.pos = { source.lnum, source.col }
					item.preview = "file"
				else
					item.preview = {
						text = vim.inspect(vim.fn.maparg(map.lhs, mode, false, true)),
						ft = "lua",
					}
				end
				table.insert(items, item)
			end
		end
	end
	-- ⚠ を先に，その中はキーの順
	table.sort(items, function(a, b)
		if (#a.waits > 0) ~= (#b.waits > 0) then
			return #a.waits > 0
		end
		if a.lhs ~= b.lhs then
			return a.lhs < b.lhs
		end
		return a.mode < b.mode
	end)
	return items
end

local function format(item)
	local line = {
		{ #item.waits > 0 and "⚠ " or "  ", "DiagnosticWarn" },
		{ item.mode .. " ", "SnacksPickerComment" },
		{ string.format("%-16s", item.lhs), "SnacksPickerLabel" },
		{ item.desc },
	}
	if item.buffer then
		table.insert(line, { " [buffer]", "SnacksPickerComment" })
	end
	if #item.waits > 0 then
		local shown = table.concat(vim.list_slice(item.waits, 1, 3), " ")
		local rest = #item.waits > 3 and string.format(" ほか %d 件", #item.waits - 3) or " "
		table.insert(line, {
			string.format("  %dms 待つ（%s%sの先頭）", vim.o.timeoutlen, shown, rest),
			"DiagnosticWarn",
		})
	end
	if not item.source then
		table.insert(line, { "  定義元なし", "SnacksPickerComment" })
	elseif item.sources > 1 then
		table.insert(line, { string.format("  候補 %d 箇所", item.sources), "SnacksPickerComment" })
	end
	return line
end

-- new_lhs（<leader>x の形）が既存のキーとかぶるものを説明する文にする
---@return string[]
local function describe_clashes(mode, new_lhs, old_lhs, bufnr)
	local raw = vim.keycode(new_lhs)
	local clashes = {}
	for _, map in ipairs(collect_maps(bufnr)[mode]) do
		local lhs = to_source_form(map.lhs)
		if lhs ~= old_lhs then
			local label = string.format("%s（%s）", lhs, map.desc or map.rhs or "")
			if map.lhs == raw then
				table.insert(clashes, "すでに使われている: " .. label)
			elseif vim.startswith(map.lhs, raw) then
				table.insert(clashes, "これの先頭になるので押したあと待たされる: " .. label)
			elseif vim.startswith(raw, map.lhs) then
				table.insert(clashes, "これが先頭になるので，" .. lhs .. " のほうが待たされる: " .. label)
			end
		end
	end
	return clashes
end

-- 定義元の行の文字列だけを書き換える。開いているバッファがあればそちらを書き換えて保存する
local function rewrite_source(item, new_lhs)
	local source = item.source
	local bufnr = vim.fn.bufnr(source.file)
	local line
	if bufnr ~= -1 and vim.api.nvim_buf_is_loaded(bufnr) then
		line = vim.api.nvim_buf_get_lines(bufnr, source.lnum - 1, source.lnum, false)[1]
	else
		line = vim.fn.readfile(source.file)[source.lnum]
	end
	-- 走査したあとにファイルが変わっていたら書き換えない
	local at = source.col + 2
	if not line or line:sub(at, at + #source.literal - 1) ~= source.literal then
		error("定義元の行が変わっています。:Keymaps を開き直してください")
	end
	local new_line = line:sub(1, at - 1) .. new_lhs .. line:sub(at + #source.literal)

	if bufnr ~= -1 and vim.api.nvim_buf_is_loaded(bufnr) then
		vim.api.nvim_buf_set_lines(bufnr, source.lnum - 1, source.lnum, false, { new_line })
		vim.api.nvim_buf_call(bufnr, function()
			vim.cmd("silent write")
		end)
	else
		local lines = vim.fn.readfile(source.file)
		lines[source.lnum] = new_line
		vim.fn.writefile(lines, source.file)
	end
end

local function offer_restart(message)
	vim.ui.select({ "今すぐ :restart で反映する", "あとで" }, { prompt = message }, function(choice)
		if choice and vim.startswith(choice, "今すぐ") then
			vim.cmd("restart")
		end
	end)
end

local function rebind(picker, item, bufnr)
	if not item then
		return
	end
	if not item.source then
		Snacks.notify.warn("定義元が見つからないキーは変えられません（プラグインや Neovim 既定のキー）")
		return
	end
	picker:close()
	vim.ui.input({ prompt = string.format("%s（%s）の新しいキー: ", item.lhs, item.desc), default = item.lhs }, function(new_lhs)
		if not new_lhs or new_lhs == "" or new_lhs == item.lhs then
			return
		end
		local apply = function()
			local ok, err = pcall(rewrite_source, item, new_lhs)
			if not ok then
				Snacks.notify.error(tostring(err))
				return
			end
			offer_restart(string.format(
				"%s:%d の %s を %s に変えました",
				vim.fn.fnamemodify(item.file, ":~:."),
				item.pos[1],
				item.lhs,
				new_lhs
			))
		end

		local clashes = describe_clashes(item.mode, new_lhs, item.lhs, bufnr)
		if #clashes == 0 then
			return apply()
		end
		vim.ui.select({ "それでも変える", "やめる" }, {
			prompt = new_lhs .. " は次のキーとかぶります\n" .. table.concat(clashes, "\n"),
		}, function(choice)
			if choice == "それでも変える" then
				apply()
			end
		end)
	end)
end

---@param filter? "own"|"conflicts"|"all"
function M.open(filter)
	filter = filter or "own"
	local bufnr = vim.api.nvim_get_current_buf()
	Snacks.picker.pick({
		title = "Keymaps (" .. filter .. ")",
		finder = function()
			return build_items(filter, bufnr)
		end,
		format = format,
		preview = "preview",
		sort = { fields = { "score:desc", "idx" } },
		confirm = "jump",
		actions = {
			rebind = function(picker, item)
				rebind(picker, item, bufnr)
			end,
		},
		win = { input = { keys = { ["<a-r>"] = { "rebind", mode = { "n", "i" } } } } },
	})
end

vim.api.nvim_create_user_command("Keymaps", function(arg)
	M.open(arg.args ~= "" and arg.args or nil)
end, {
	desc = "キーマップの一覧と変更",
	nargs = "?",
	complete = function()
		return { "own", "conflicts", "all" }
	end,
})

return M
