-- ~/.config/nvim-local/lua/local_plugin/<name>.lua は lazy.nvim の spec として書いてある。
-- Nixvim に lazy.nvim は無いので、opts だけを取り出して重ねる
local M = {}

---@param name string
---@param opts table
---@return table
function M.extend(name, opts)
	local path = vim.fn.expand("~/.config/nvim-local/lua/local_plugin/" .. name .. ".lua")
	if not vim.uv.fs_stat(path) then
		return opts
	end
	local spec = dofile(path)
	return vim.tbl_deep_extend("force", opts, type(spec.opts) == "table" and spec.opts or {})
end

return M
