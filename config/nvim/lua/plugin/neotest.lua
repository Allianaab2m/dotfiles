-- gotestsum は mise でプロジェクトごとに入れるので、shim はあっても動かないことがある。
-- 実際に起動できたときだけ使い、だめなら go test -json に戻す
local function go_runner()
	local ok, res = pcall(function()
		return vim.system({ "gotestsum", "--version" }):wait()
	end)
	return (ok and res.code == 0) and "gotestsum" or "go"
end

--- @param lhs string
--- @param fn fun(neotest: table)
--- @param desc string
local function key(lhs, fn, desc)
	return {
		lhs,
		function()
			fn(require("neotest"))
		end,
		desc = desc,
	}
end

return {
	"nvim-neotest/neotest",
	dependencies = {
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
		"antoinemadec/FixCursorHold.nvim",
		"marilari88/neotest-vitest",
		{ "fredrikaverpil/neotest-golang", version = "*" },
	},
	cmd = { "Neotest" },
	-- テストファイルを開いた時点で読み込み、実行前からレンズ（lua/config/neotest_lens.lua）を出す
	event = {
		"BufReadPost *_test.go",
		"BufReadPost *.test.ts,*.test.tsx,*.spec.ts,*.spec.tsx",
	},
	keys = {
		key("<leader>nn", function(n)
			n.run.run()
		end, "Run Nearest Test"),
		key("<leader>nf", function(n)
			n.run.run(vim.fn.expand("%"))
		end, "Run File Tests"),
		key("<leader>nl", function(n)
			n.run.run_last()
		end, "Run Last Test"),
		key("<leader>no", function(n)
			n.pretty_output.open()
		end, "Test Output"),
		key("<leader>ns", function(n)
			n.summary.toggle()
		end, "Test Summary"),
	},
	config = function()
		require("neotest").setup({
			adapters = {
				require("neotest-vitest"),
				require("neotest-golang")({ runner = go_runner() }),
			},
			consumers = {
				lens = require("config.neotest_lens"),
				pretty_output = require("config.neotest_output"),
			},
			-- neotest 自身の float（サマリーから開く出力など）にも枠を付ける
			floating = { border = "rounded", max_width = 0.85, max_height = 0.8 },
			-- 結果はレンズに出すので、サインカラムのアイコンは重複になる
			status = { enabled = false },
		})
	end,
}
