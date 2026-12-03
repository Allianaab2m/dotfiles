require("core.plugin").init()
local lazy = require("lazy")

if vim.env.NVIM_COLORSCHEME == nil then
	vim.env.NVIM_COLORSCHEME = "beryl"
end

-- dotfiles に置かない設定は ~/.config/nvim-local に重ねる（無ければ何もしない）。
-- runtimepath に足すので lsp/ after/ ftplugin/ はそのままマージされ、
-- lua/local_plugin/ の spec は同名 plugin の opts にマージされる。
-- 新しい plugin を足すと lazy-lock.json に名前が載るので，既存 plugin の上書きに留める
local spec = { { import = "plugin" } }
local rtp_paths = {}
local overlay = vim.fn.stdpath("config") .. "-local"
if vim.uv.fs_stat(overlay) then
	vim.opt.runtimepath:append(overlay)
	vim.list_extend(rtp_paths, { overlay, overlay .. "/after" })
	if vim.uv.fs_stat(overlay .. "/lua/local_plugin") then
		table.insert(spec, { import = "local_plugin" })
	end
end

lazy.setup({
	spec = spec,
	defaults = { lazy = true },
	install = { missing = true, colorscheme = { "0x96f" } },
	checker = { enabled = false },
	concurrency = 64,
	performance = {
		cache = {
			enabled = true,
		},
		rtp = {
			-- lazy は起動時に runtimepath を作り直すので，overlay はここでも渡す
			paths = rtp_paths,
			disabled_plugins = {
				"gzip",
				"matchit",
				"matchparen",
				"netrwPlugin",
				"netrw",
				"tarPlugin",
				"tar",
				"tohtml",
				"tutor",
				"zipPlugin",
				"zip",
			},
		},
	},
})
