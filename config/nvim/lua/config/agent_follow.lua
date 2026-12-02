-- Agent follow: when Claude Code edits a file in the sibling herdr pane, show it
-- here. The PostToolUse hook (config/bin/claude-nvim-follow) reaches this
-- instance through the workspace socket published by config/herdr.lua and
-- calls follow().

local herdr = require("config.herdr")

local M = {}

-- Per Neovim instance, not per workspace: the hook only ever reaches one
-- instance, so a state shared through a file would just be a second source of
-- truth to keep in sync. Starts ON, since following is the reason to open an
-- agent next to the editor.
local enabled = true

--- Whether a hook can reach this instance at all. Outside herdr there is no
--- sibling agent pane, so there is nothing to follow.
local function reachable()
	return herdr.enabled
end

--- True when follow() should act.
function M.active()
	return enabled and reachable()
end

function M.toggle()
	if not reachable() then
		vim.notify("Agent follow: not inside herdr, nothing to follow", vim.log.levels.WARN)
		return
	end
	enabled = not enabled
	vim.notify("Agent follow: " .. (enabled and "ON" or "OFF"))
	vim.cmd.redrawstatus()
end

--- Statusline text. Empty where following cannot happen, so the indicator never
--- claims ON for an instance no hook can reach.
function M.status()
	if not reachable() then
		return ""
	end
	return enabled and "Agent:ON" or "Agent:OFF"
end

--- A window that holds a file for editing: not a terminal, filer, prompt,
--- float, or a diff (claudecode's review windows are diffs).
---@param win integer
local function editable(win)
	if win == 0 or not vim.api.nvim_win_is_valid(win) then
		return false
	end
	if vim.api.nvim_win_get_config(win).relative ~= "" or vim.wo[win].diff then
		return false
	end
	return vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
end

--- The window to show the agent's edit in: the current one, else the previous
--- one, else any editable window of this tab. Never creates a split.
local function target_window()
	local current = vim.api.nvim_get_current_win()
	if editable(current) then
		return current
	end
	local previous = vim.fn.win_getid(vim.fn.winnr("#"))
	if editable(previous) then
		return previous
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if editable(win) then
			return win
		end
	end
end

---@class config.agent_follow.Target
---@field file string absolute path
---@field line? integer 1-based; wins over text
---@field text? string one line of the new content, searched literally

--- Whether `file` belongs to the project this Neovim works on: under the git
--- root of the current directory, or the directory itself outside git. Agents
--- also write their own memory, skills and settings (~/.claude/...); those must
--- not take over the editor. Symlinks are resolved on both sides, since
--- dotfiles and macOS /tmp would otherwise never match.
---@param file string absolute
local function in_project(file)
	local cwd = vim.fn.getcwd()
	local root = vim.fs.root(cwd, ".git") or cwd
	local real_root = vim.uv.fs_realpath(root) or root
	local real_file = vim.uv.fs_realpath(file) or file
	return vim.fs.relpath(real_root, real_file) ~= nil
end

---@param target config.agent_follow.Target
local function show(target)
	-- Outside the project: stay silent. A notice per skipped edit would fire
	-- for every memory or settings write the agent makes.
	if not vim.uv.fs_stat(target.file) or not in_project(target.file) then
		return
	end

	local buf = vim.fn.bufnr(target.file)
	local loaded = buf ~= -1 and vim.api.nvim_buf_is_loaded(buf)
	if loaded and vim.bo[buf].modified then
		-- Reloading would either drop the unsaved edits or block on the W12
		-- prompt; showing the stale buffer would point at the wrong lines.
		vim.notify(
			("Agent follow: %s has unsaved changes, not following"):format(vim.fn.fnamemodify(target.file, ":~:.")),
			vim.log.levels.WARN
		)
		return
	end
	if loaded then
		vim.cmd.checktime(buf)
	end

	-- Typing in insert mode would land in whichever buffer we switch to, so only
	-- the reload above happens while the user is mid-edit.
	if vim.api.nvim_get_mode().mode:sub(1, 1) ~= "n" then
		return
	end

	local win = target_window()
	if not win then
		return
	end

	vim.api.nvim_win_call(win, function()
		if loaded then
			vim.api.nvim_win_set_buf(win, buf)
		else
			vim.cmd.edit(vim.fn.fnameescape(target.file))
		end

		if target.line then
			pcall(vim.api.nvim_win_set_cursor, win, { target.line, 0 })
		elseif target.text and target.text ~= "" then
			-- \V: the text is code, not a pattern. First match from the top; a
			-- line repeated earlier in the file wins over the edited one.
			vim.fn.cursor(1, 1)
			vim.fn.search("\\V" .. vim.fn.escape(target.text, "\\"), "cW")
		end
		vim.cmd.normal({ args = { "zz" }, bang = true })
	end)
end

--- Entry point for the PostToolUse hook (config/bin/claude-nvim-follow), called
--- over RPC with --remote-expr. Returns at once: the hook waits for this call,
--- and Claude waits for the hook.
---@param target config.agent_follow.Target
function M.follow(target)
	if not M.active() or type(target) ~= "table" or type(target.file) ~= "string" then
		return 0
	end
	vim.schedule(function()
		show(target)
	end)
	return 1
end

return M
