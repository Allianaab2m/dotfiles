-- Neovim as the control plane of a herdr workspace.
--
-- Two jobs:
--   1. Publish this instance's RPC socket at a workspace-scoped path, so panes
--      herdr launched on its own (hunk via prefix+d, a bare shell, an agent)
--      can route "open this file" back here through config/bin/nvim-open.
--   2. Wrap the herdr CLI, so long-lived TUIs go into sibling panes instead of
--      being nested inside a :terminal.

local M = {}

local workspace = vim.env.HERDR_WORKSPACE_ID or ""

--- True when this Neovim runs inside a herdr pane.
M.enabled = vim.env.HERDR_ENV == "1" and workspace ~= ""

--- Address of the socket this instance published, nil when another Neovim in
--- the same workspace got there first.
M.sock = nil

local function cache_file(ext)
	return vim.fs.joinpath(vim.fn.stdpath("cache"), ("herdr-%s.%s"):format(workspace, ext))
end

--- Absolute path of the $EDITOR shim. ~/.config/nvim is a symlink into the
--- dotfiles checkout, so the sibling bin/ directory is found by resolving it;
--- $PATH is the fallback for hosts where home-manager linked it instead.
local function resolve_shim()
	local config = vim.uv.fs_realpath(vim.fn.stdpath("config"))
	if config then
		local path = vim.fs.joinpath(vim.fs.dirname(config), "bin", "nvim-open")
		if vim.uv.fs_stat(path) then
			return path
		end
	end
	return "nvim-open"
end

M.shim = resolve_shim()

--- Environment for processes that should treat this Neovim as their editor.
---@param extra? table<string, string>
function M.env(extra)
	return vim.tbl_extend("force", {
		EDITOR = M.shim,
		VISUAL = M.shim,
		NVIM_OPEN_SOCK = M.sock or vim.v.servername,
	}, extra or {})
end

local function claim_socket()
	local sock = cache_file("sock")
	if vim.uv.fs_stat(sock) then
		local ok, chan = pcall(vim.fn.sockconnect, "pipe", sock, { rpc = true })
		if ok and chan and chan > 0 then
			pcall(vim.fn.chanclose, chan)
			return nil -- a live Neovim already owns this workspace
		end
		os.remove(sock)
	end
	local ok, err = pcall(vim.fn.serverstart, sock)
	if not ok then
		-- Staying quiet here would leave panes herdr starts on its own with no
		-- way to reach this instance, and nvim-open would silently nest instead.
		vim.notify(("herdr: could not publish %s (%s)"):format(sock, err), vim.log.levels.WARN)
		return nil
	end
	return sock
end

function M.setup()
	if not M.enabled then
		return
	end

	M.sock = claim_socket()
	if not M.sock then
		return
	end

	-- The shim focuses this tab before opening, so record which one we are.
	local tab_file = cache_file("tab")
	if vim.env.HERDR_TAB_ID then
		local fd = io.open(tab_file, "w")
		if fd then
			fd:write(vim.env.HERDR_TAB_ID)
			fd:close()
		end
	end

	vim.api.nvim_create_autocmd("VimLeavePre", {
		desc = "Release this workspace's herdr <-> Neovim handles",
		callback = function()
			os.remove(M.sock)
			os.remove(tab_file)
		end,
	})
end

---@param args string[]
---@return table? decoded JSON response
local function call(args)
	local cmd = { "herdr" }
	vim.list_extend(cmd, args)

	local out = vim.system(cmd, { text = true }):wait()
	if out.code ~= 0 then
		local detail = vim.trim(out.stderr or "")
		vim.notify(("herdr %s failed: %s"):format(table.concat(args, " "), detail), vim.log.levels.ERROR)
		return nil
	end

	local ok, decoded = pcall(vim.json.decode, out.stdout or "")
	return ok and decoded or nil
end

local function append_env(args, env)
	for key, value in pairs(env) do
		table.insert(args, "--env")
		table.insert(args, ("%s=%s"):format(key, value))
	end
end

--- Fallback for the same commands outside herdr: a terminal owned by Neovim.
local function terminal(cmd, opts)
	if package.loaded["snacks"] or pcall(require, "snacks") then
		require("snacks").terminal.open(cmd, { cwd = opts.cwd, env = opts.env })
		return "terminal"
	end
	vim.cmd.tabnew()
	vim.fn.jobstart(cmd, { term = true, cwd = opts.cwd, env = opts.env })
	return "terminal"
end

---@class config.herdr.Opts
---@field cwd? string
---@field env? table<string, string>
---@field direction? "right"|"down" pane only
---@field ratio? number pane only
---@field label? string tab only
---@field focus? boolean defaults to true

---@param kind "pane"|"tab"
---@param cmd string
---@param opts config.herdr.Opts
local function spawn(kind, cmd, opts)
	opts = opts or {}
	local env = M.env(opts.env)

	if not M.enabled then
		return terminal(cmd, { cwd = opts.cwd, env = env })
	end

	local args
	if kind == "pane" then
		args = { "pane", "split", "--current", "--direction", opts.direction or "right" }
		if opts.ratio then
			vim.list_extend(args, { "--ratio", tostring(opts.ratio) })
		end
	else
		args = { "tab", "create" }
		if opts.label then
			vim.list_extend(args, { "--label", opts.label })
		end
	end
	if opts.cwd then
		vim.list_extend(args, { "--cwd", opts.cwd })
	end
	table.insert(args, opts.focus == false and "--no-focus" or "--focus")
	append_env(args, env)

	local res = call(args)
	local pane = kind == "pane" and vim.tbl_get(res or {}, "result", "pane", "pane_id")
		or vim.tbl_get(res or {}, "result", "root_pane", "pane_id")
	if not pane then
		vim.notify("herdr " .. kind .. ": no pane id in response", vim.log.levels.ERROR)
		return nil
	end

	call({ "pane", "run", pane, cmd })
	return pane
end

--- Run `cmd` in a sibling pane of this one.
---@param cmd string
---@param opts? config.herdr.Opts
function M.pane(cmd, opts)
	return spawn("pane", cmd, opts)
end

--- Run `cmd` in a new tab of this workspace.
---@param cmd string
---@param opts? config.herdr.Opts
function M.tab(cmd, opts)
	return spawn("tab", cmd, opts)
end

M.setup()

return M
