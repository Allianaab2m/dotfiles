-- 補完が出なくなったときの切り分けと再起動。
--
-- :LspDoctor (<leader>li)
--   今のバッファに付いている各クライアントへ textDocument/completion を直接投げ、
--   blink を通さずに「サーバーが返すか」を確かめる。
--     - 全部「N 件」で返る        → サーバーは生きている。blink 側を疑う
--     - 「応答なし」「停止済み」   → そのサーバーがハング / 死亡している。<leader>lr で直る
--     - そもそもクライアントがいない → attach されていない（root 判定・filetype を疑う）
-- :lsp restart (<leader>lr)
--   今のバッファに付いているクライアントを再起動する（Neovim 0.12 標準）。

local M = {}

local TIMEOUT_MS = 5000

local function pending_count(client)
	local n = 0
	for _, req in pairs(client.requests or {}) do
		if req.type == "pending" then
			n = n + 1
		end
	end
	return n
end

---@param client vim.lsp.Client
---@param bufnr integer
---@param done fun(msg: string)
local function probe(client, bufnr, done)
	if client:is_stopped() then
		return done("停止済み")
	end
	if not client:supports_method("textDocument/completion", bufnr) then
		return done("補完非対応（対象外）")
	end

	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	local started = vim.uv.hrtime()
	local finished = false

	local ok, id = client:request("textDocument/completion", params, function(err, result)
		if finished then
			return
		end
		finished = true
		local ms = math.floor((vim.uv.hrtime() - started) / 1e6)
		if err then
			return done(("エラー: %s (%dms)"):format(err.message or vim.inspect(err), ms))
		end
		local items = result and (result.items or result) or {}
		done(("%d 件 (%dms)"):format(#items, ms))
	end, bufnr)

	if not ok then
		finished = true
		return done("リクエストを送れない（接続が切れている）")
	end

	vim.defer_fn(function()
		if finished then
			return
		end
		finished = true
		pcall(client.cancel_request, client, id)
		done(("%d 秒応答なし（ハングの疑い）"):format(TIMEOUT_MS / 1000))
	end, TIMEOUT_MS)
end

function M.run()
	local bufnr = vim.api.nvim_get_current_buf()
	local clients = vim.lsp.get_clients({ bufnr = bufnr })

	if #clients == 0 then
		vim.notify(("LspDoctor: このバッファ (ft=%s) に LSP が付いていません"):format(vim.bo.filetype), vim.log.levels.WARN)
		return
	end

	local lines = {}
	local remaining = #clients
	local blink = package.loaded["blink.cmp"] and "読み込み済み" or "未読み込み"

	for _, client in ipairs(clients) do
		local pending = pending_count(client)
		probe(client, bufnr, function(msg)
			table.insert(lines, ("%s [id=%d, 未応答リクエスト %d]: %s"):format(client.name, client.id, pending, msg))
			remaining = remaining - 1
			if remaining == 0 then
				table.sort(lines)
				table.insert(lines, 1, ("blink.cmp: %s"):format(blink))
				vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "LspDoctor" })
			end
		end)
	end
end

vim.api.nvim_create_user_command("LspDoctor", M.run, { desc = "補完が出ないときに各 LSP の応答を確かめる" })

vim.keymap.set("n", "<leader>li", M.run, { desc = "LSP doctor (補完の切り分け)" })
vim.keymap.set("n", "<leader>lr", "<cmd>lsp restart<cr>", { desc = "LSP restart (このバッファ)" })

return M
