-- neotest の consumer。テストの上にコードレンズ風の仮想行を出す。
--   未実行   ▶ run  <leader>nn
--   実行中   … running
--   成功     ✓ passed
--   失敗     ✗ failed  <leader>no: output
-- 実行そのものは neotest に任せ、ここは表示だけを持つ。
-- 作りは neotest 本体の status consumer（lua/neotest/consumers/status.lua）に合わせている。
local nio = require("nio")

local namespace = vim.api.nvim_create_namespace("neotest-lens")

local LABELS = {
	idle = { { "▶ run", "LspCodeLens" }, { "  <leader>nn", "Comment" } },
	running = { { "… running", "NeotestRunning" } },
	passed = { { "✓ passed", "NeotestPassed" } },
	failed = { { "✗ failed", "NeotestFailed" }, { "  <leader>no: output", "Comment" } },
	skipped = { { "⊘ skipped", "NeotestSkipped" } },
}

local LENS_TYPES = { test = true, namespace = true }

return function(client)
	local function status_of(pos, adapter_id, results)
		if results[pos.id] then
			return results[pos.id].status
		end
		if client:is_running(pos.id, { adapter = adapter_id }) then
			return "running"
		end
		return "idle"
	end

	local function render(adapter_id, file_path)
		local bufnr = nio.fn.bufnr(file_path)
		if bufnr == -1 or not nio.api.nvim_buf_is_valid(bufnr) then
			return
		end
		local tree = client:get_position(file_path, { adapter = adapter_id })
		if not tree then
			return
		end
		local results = client:get_results(adapter_id)
		local line_count = nio.api.nvim_buf_line_count(bufnr)

		nio.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)
		for _, node in tree:iter_nodes() do
			local pos = node:data()
			local row = pos.range and pos.range[1]
			if LENS_TYPES[pos.type] and row and row < line_count then
				local text = nio.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ""
				local indent = text:match("^%s*"):gsub("\t", string.rep(" ", vim.bo[bufnr].tabstop))
				local chunks = { { indent, "" } }
				vim.list_extend(chunks, LABELS[status_of(pos, adapter_id, results)] or LABELS.idle)
				nio.api.nvim_buf_set_extmark(bufnr, namespace, row, 0, {
					virt_lines = { chunks },
					virt_lines_above = true,
				})
			end
		end
	end

	--- @param adapter_id string
	--- @param position_ids string[]
	local function render_positions(adapter_id, position_ids)
		local files = {}
		for _, pos_id in ipairs(position_ids) do
			local node = client:get_position(pos_id, { adapter = adapter_id })
			if node and node:data().type ~= "dir" then
				files[node:data().path] = true
			end
		end
		for file_path in pairs(files) do
			render(adapter_id, file_path)
		end
	end

	client.listeners.discover_positions = function(adapter_id, tree)
		if tree:data().type == "file" then
			render(adapter_id, tree:data().id)
		end
	end

	client.listeners.test_file_focused = function(adapter_id, file_path)
		render(adapter_id, file_path)
	end

	client.listeners.run = function(adapter_id, _, position_ids)
		render_positions(adapter_id, position_ids)
	end

	client.listeners.results = function(adapter_id, results)
		render_positions(adapter_id, vim.tbl_keys(results))
	end

	-- neotest のクライアントは API を呼ばれるまで起動せず、テストの発見もしない。
	-- それだと実行前にレンズが出ないので、ここで起動しておく
	nio.run(function()
		client:get_adapters()
	end)

	return {}
end
