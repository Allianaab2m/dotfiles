-- Taskfile のタスクを snacks picker で選んで overseer で実行し、完了を vim.notify で通知する。
-- 通知は既定の component_aliases.default に含まれる on_complete_notify が出す。
--
-- overseer の :OverseerRun（vim.ui.select）はタスク名しか検索できず、何が実行されるかも見えない。
-- タスクが数百ある Taskfile では選びにくいので、`task --list-all --json` から
-- 自前で picker を作る。JSON には定義の場所（include 先の Taskfile と行）が入っているので、
-- プレビューにタスクの定義（cmds など）をそのまま出せる。

-- picker の finder。`task --list-all` を待つあいだ picker を止めないよう，コルーチンを中断して
-- 結果を待つ（その間 picker は開いていて，スピナーが出る）。タスクが数百あると 0.1 秒ほどかかる
---@param root string
local function task_finder(root)
	return function(_, ctx)
		---@async
		return function(cb)
			local result
			vim.system({ "task", "--list-all", "--json" }, { cwd = root, text = true }, function(out)
				vim.schedule(function()
					result = out
					ctx.async:resume()
				end)
			end)
			while not result do
				ctx.async:suspend()
			end

			if result.code ~= 0 then
				vim.schedule(function()
					vim.notify(vim.trim(result.stderr), vim.log.levels.ERROR, { title = "task --list-all" })
				end)
				return
			end

			for _, task in ipairs(vim.json.decode(result.stdout).tasks) do
				local aliases = table.concat(task.aliases or {}, " ")
				cb({
					-- 検索対象。名前だけでなく説明とエイリアスでも引けるようにする
					text = table.concat({ task.name, task.desc, aliases }, " "),
					name = task.name,
					desc = task.desc,
					aliases = aliases,
					file = task.location.taskfile,
					pos = { task.location.line, task.location.column - 1 },
				})
			end
		end
	end
end

---@param root string
local function pick_task(root)
	Snacks.picker.pick({
		title = "Task",
		finder = task_finder(root),
		preview = "file",
		format = function(item)
			local line = { { item.name, "SnacksPickerLabel" } }
			if item.aliases ~= "" then
				table.insert(line, { " (" .. item.aliases .. ")", "SnacksPickerDelim" })
			end
			table.insert(line, { "  " .. item.desc, "SnacksPickerComment" })
			return line
		end,
		confirm = function(picker, item)
			picker:close()
			if item then
				require("overseer").new_task({ cmd = { "task", item.name }, cwd = root }):start()
			end
		end,
		-- 実行せずに定義を開く
		win = { input = { keys = { ["<a-e>"] = { "jump", mode = { "n", "i" } } } } },
	})
end

return {
	"stevearc/overseer.nvim",
	cmd = { "OverseerRun", "OverseerToggle" },
	opts = {},
	keys = {
		{
			"<leader>or",
			function()
				-- バッファの位置に関係なく、git root の Taskfile を対象にする
				pick_task(vim.fs.root(0, ".git") or vim.fn.getcwd())
			end,
			desc = "Run Task (git root)",
		},
		{ "<leader>oR", "<cmd>OverseerRun<cr>", desc = "Run Task (overseer templates)" },
		{ "<leader>ot", "<cmd>OverseerToggle<cr>", desc = "Toggle Task List" },
	},
}
