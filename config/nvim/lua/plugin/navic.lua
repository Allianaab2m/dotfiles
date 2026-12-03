-- Breadcrumb in the winbar: the path from the git root (config/winbar.lua),
-- followed by the enclosing class / function from the LSP document symbol tree.

local GROUP = "navic-winbar"
local WINBAR = " %{%v:lua.require'config.winbar'.render()%}"

--- @param win integer
local function refresh(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end

	-- Floating windows (hover, pickers, oil previews) get no breadcrumb.
	if vim.api.nvim_win_get_config(win).relative ~= "" then
		return
	end

	-- Only real files get a breadcrumb: no terminals, quickfix, help, oil, etc.
	-- The navic part is added by config.winbar once LSP has attached.
	local buf = vim.api.nvim_win_get_buf(win)
	local is_file = vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= ""
	local value = is_file and WINBAR or ""

	if vim.api.nvim_get_option_value("winbar", { scope = "local", win = win }) ~= value then
		vim.api.nvim_set_option_value("winbar", value, { scope = "local", win = win })
	end
end

return {
	"SmiteshP/nvim-navic",
	cond = not is_vscode(),
	lazy = true,
	init = function()
		-- Suppress "navic is not attached to buffer" when winbar is evaluated
		-- a moment before/after attaching.
		vim.g.navic_silence = true

		require("core.plugin").on_attach(function(client, bufnr)
			if client:supports_method("textDocument/documentSymbol") then
				require("nvim-navic").attach(client, bufnr)
			end
		end)

		local group = vim.api.nvim_create_augroup(GROUP, { clear = true })

		vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
			group = group,
			callback = function(args)
				-- Deferred so the attach above has run, and so every window
				-- showing this buffer is updated, not just the current one.
				vim.schedule(function()
					for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
						refresh(win)
					end
				end)
			end,
		})

		vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "WinNew" }, {
			group = group,
			callback = function()
				refresh(vim.api.nvim_get_current_win())
			end,
		})
	end,
	opts = {
		highlight = true,
		separator = " › ",
		depth_limit = 5,
		lsp = { auto_attach = false },
	},
}
