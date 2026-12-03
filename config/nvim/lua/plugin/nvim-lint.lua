return {
	"mfussenegger/nvim-lint",
	ft = { "kotlin" },
	config = function()
		local lint = require("lint")

		lint.linters_by_ft = {
			kotlin = { "ktlint" },
		}

		local function lint_current_buffer()
			if vim.bo.filetype == "kotlin" then
				-- spotless 経由で ktlint の版を固定しているリポジトリでは，
				-- brew の最新版だと新しい standard ルールがローカルだけで発火して CI と食い違う。
				if vim.fn.executable("ktlint") == 0 then
					return
				end

				-- ktlint は --stdin のとき cwd 基準で .editorconfig を探索する。
				-- ktlint_standard_* の無効化をサブディレクトリの .editorconfig に置くリポジトリがあるため、
				-- リポジトリルート（root = true）で探索が止まらないようバッファのディレクトリを渡す。
				lint.linters.ktlint.cwd = vim.fn.expand("%:p:h")
			end

			lint.try_lint()
		end

		vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
			group = vim.api.nvim_create_augroup("nvim_lint", { clear = true }),
			callback = lint_current_buffer,
		})

		-- ft でロードされる時点で当該バッファの BufReadPost は既に発火済みなので、初回は明示的に走らせる。
		lint_current_buffer()
	end,
}
