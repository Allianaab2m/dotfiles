-- The review loop. hunk and tuicr keep running in herdr panes; Neovim drives
-- them over their CLIs and pulls their state back into buffers and quickfix.

local herdr = require("config.herdr")

local function repo_root()
	return vim.fs.root(0, ".git") or assert(vim.uv.cwd())
end

--- Run a `hunk session` subcommand against the live session of this repo.
---@param args string[]
---@return table? decoded JSON response
local function session(args)
	local cmd = { "hunk", "session" }
	vim.list_extend(cmd, args)
	vim.list_extend(cmd, { "--repo", repo_root(), "--json" })

	local out = vim.system(cmd, { text = true }):wait()
	if out.code ~= 0 then
		-- The common failure is "no live session": hunk is simply not open here.
		vim.notify("hunk: " .. vim.trim(out.stderr ~= "" and out.stderr or out.stdout), vim.log.levels.WARN)
		return nil
	end

	local ok, decoded = pcall(vim.json.decode, out.stdout or "")
	return ok and decoded or nil
end

local function open_hunk(args)
	local cmd = args ~= "" and ("hunk diff --watch %s"):format(args) or "hunk diff --watch"
	herdr.tab(cmd, { cwd = repo_root(), label = "hunk" })
end

local function open_tuicr(args)
	local cmd = args ~= "" and ("tuicr %s"):format(args) or "tuicr"
	herdr.tab(cmd, { cwd = repo_root(), label = "tuicr" })
end

--- Point the live hunk session at the cursor position.
local function navigate_here()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		vim.notify("hunk: this buffer has no file", vim.log.levels.WARN)
		return
	end

	local relative = vim.fs.relpath(repo_root(), file)
	if not relative then
		vim.notify("hunk: " .. file .. " is outside " .. repo_root(), vim.log.levels.WARN)
		return
	end

	session({ "navigate", "--file", relative, "--new-line", tostring(vim.api.nvim_win_get_cursor(0)[1]) })
end

--- Jump to whatever the live hunk session has selected.
local function follow_hunk()
	local context = vim.tbl_get(session({ "context" }) or {}, "context")
	if not context then
		return
	end

	local path = vim.tbl_get(context, "selectedFile", "path")
	if not path then
		vim.notify("hunk: no file selected", vim.log.levels.INFO)
		return
	end

	vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(repo_root(), path)))
	local line = math.max(1, vim.tbl_get(context, "selectedHunk", "newRange", 1) or 1)
	pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
	vim.cmd.normal({ args = { "zz" }, bang = true })
end

--- Collect the live session's review comments into quickfix.
local function comments_to_quickfix()
	local response = session({ "comment", "list" })
	if not response then
		return
	end

	local root = repo_root()
	local items = {}
	for _, comment in ipairs(response.comments or {}) do
		table.insert(items, {
			filename = vim.fs.joinpath(root, comment.filePath),
			lnum = tonumber(comment.line) or 1,
			text = ("[%s] %s"):format(comment.side or "?", vim.trim((comment.summary or ""):gsub("%s+", " "))),
		})
	end

	if #items == 0 then
		vim.notify("hunk: the live session has no comments", vim.log.levels.INFO)
		return
	end

	vim.fn.setqflist({}, "r", { title = "hunk comments", items = items })
	vim.cmd.copen()
end

local command = vim.api.nvim_create_user_command

command("HunkDiff", function(arg)
	open_hunk(arg.args)
end, { desc = "Open hunk in a herdr tab", nargs = "*", complete = "file" })

command("HunkHere", navigate_here, { desc = "Point the live hunk session at the cursor" })
command("HunkFollow", follow_hunk, { desc = "Jump to hunk's selected file and hunk" })
command("HunkComments", comments_to_quickfix, { desc = "Load hunk review comments into quickfix" })

command("Tuicr", function(arg)
	open_tuicr(arg.args)
end, { desc = "Open tuicr in a herdr tab", nargs = "*" })

local map = vim.keymap.set
map("n", "<leader>rd", "<cmd>HunkDiff<cr>", { desc = "Review: hunk diff (herdr tab)" })
map("n", "<leader>rh", "<cmd>HunkHere<cr>", { desc = "Review: send cursor to hunk" })
map("n", "<leader>rf", "<cmd>HunkFollow<cr>", { desc = "Review: follow hunk's selection" })
map("n", "<leader>rc", "<cmd>HunkComments<cr>", { desc = "Review: hunk comments to quickfix" })
map("n", "<leader>rt", "<cmd>Tuicr<cr>", { desc = "Review: tuicr (herdr tab)" })
