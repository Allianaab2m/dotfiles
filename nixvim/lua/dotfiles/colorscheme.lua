-- 配色は $NVIM_COLORSCHEME で選ぶ（既定は beryl）。
-- beryl は開発中の clone を直接読むので Nix の store には入れない。clone が無いホストでは catppuccin にする
local M = {}

local beryl = vim.fn.expand("~/ghq/github.com/Allianaab2m/beryl.vim")

local function catppuccin(name)
	require("catppuccin").setup({
		transparent_background = true,
		integrations = {
			navic = { enabled = true, custom_bg = "NONE" },
		},
		lsp_styles = {
			virtual_text = {
				errors = { "italic" },
				hints = { "italic" },
				warnings = { "italic" },
				information = { "italic" },
				ok = { "italic" },
			},
			underlines = {
				errors = { "undercurl" },
				hints = { "undercurl" },
				warnings = { "undercurl" },
				information = { "undercurl" },
				ok = { "undercurl" },
			},
			inlay_hints = { background = true },
		},
	})
	vim.cmd.colorscheme(name)
end

function M.setup()
	local name = vim.env.NVIM_COLORSCHEME or "beryl"
	if name == "beryl" and not vim.uv.fs_stat(beryl) then
		name = "catppuccin-mocha"
	end
	-- lualine の theme もこの値を見る
	vim.env.NVIM_COLORSCHEME = name

	if name == "beryl" then
		vim.opt.runtimepath:prepend(beryl)
		require("beryl").setup({ transparent = false })
		vim.cmd.colorscheme("beryl")
	elseif vim.startswith(name, "catppuccin") then
		catppuccin(name)
	else
		vim.cmd.colorscheme(name)
	end
end

return M
