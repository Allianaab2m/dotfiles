-- The review loop. Agent comments (config/bin/nvim-review) are drawn in
-- buffers here. hunk and tuicr keep running in herdr panes for browsing whole
-- diffs; Neovim drives them over their CLIs and pulls their state back into
-- buffers and quickfix.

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

-- Agent review comments: written by agents through config/bin/nvim-review,
-- stored by config/review_store, shown here as virtual lines above the line
-- they talk about. Extmark ids are the comment ids, so a mark under the cursor
-- names the comment to resolve, and marks follow edits while the buffer is open.

local store = require("config.review_store")

local M = {}

local ns = vim.api.nvim_create_namespace("agent_review")

---@type table<string, config.review_store.Comment[]> git_dir -> comments
local cache = {}

--- The worktree a buffer belongs to, memoised on the buffer. Plain checkouts
--- are resolved without spawning git; linked worktrees (.git is a file) ask git.
---@param buf integer
---@return config.review_store.Repo?
local function repo_for(buf)
	if vim.b[buf].agent_review_repo ~= nil then
		return vim.b[buf].agent_review_repo or nil
	end
	local name = vim.api.nvim_buf_get_name(buf)
	local root = name ~= "" and vim.fs.root(name, ".git") or nil
	local repo
	if root then
		local dot_git = vim.fs.joinpath(root, ".git")
		if vim.fn.isdirectory(dot_git) == 1 then
			repo = { root = root, git_dir = dot_git, path = vim.fs.joinpath(dot_git, "agent-review.json") }
		else
			repo = store.repo(root)
		end
	end
	vim.b[buf].agent_review_repo = repo or false
	return repo
end

---@param repo config.review_store.Repo
---@return config.review_store.Comment[]
local function comments_of(repo)
	if not cache[repo.git_dir] then
		local ok, comments = pcall(store.read, repo)
		if not ok then
			vim.notify(tostring(comments), vim.log.levels.ERROR)
			comments = {}
		end
		cache[repo.git_dir] = comments
	end
	return cache[repo.git_dir]
end

--- Lines of a comment as virtual text: summary first, rationale dimmed.
---@param c config.review_store.Comment
local function virt_lines(c)
	local lines = {}
	local prefix = ("  [%d] "):format(c.id)
	for i, text in ipairs(vim.split(c.summary, "\n", { trimempty = true })) do
		table.insert(lines, { { (i == 1 and prefix or (" "):rep(#prefix)) .. text, "DiagnosticVirtualTextInfo" } })
	end
	for _, text in ipairs(vim.split(c.rationale or "", "\n", { trimempty = true })) do
		table.insert(lines, { { (" "):rep(#prefix) .. text, "Comment" } })
	end
	return lines
end

--- Redraw the comments of one buffer from the cache.
---@param buf integer
local function render(buf)
	if not vim.api.nvim_buf_is_loaded(buf) then
		return
	end
	vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	if vim.bo[buf].buftype ~= "" then
		return
	end
	local repo = repo_for(buf)
	if not repo then
		return
	end
	local relative = store.relative(repo, vim.api.nvim_buf_get_name(buf))
	if not relative then
		return
	end
	local last = vim.api.nvim_buf_line_count(buf)
	for _, c in ipairs(comments_of(repo)) do
		if c.file == relative then
			-- The file may have shrunk since the comment was written; keep the
			-- comment visible at the end rather than dropping it.
			local row = math.min(c.line, last) - 1
			vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
				id = c.id,
				virt_lines = virt_lines(c),
				virt_lines_above = true,
				sign_text = "▍",
				sign_hl_group = "DiagnosticSignInfo",
			})
		end
	end
end

--- Re-read every comment file and redraw all loaded buffers. Called over RPC by
--- nvim-review after each write.
function M.reload()
	cache = {}
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		render(buf)
	end
end

--- Current line of comment `c`: its extmark when the buffer is loaded (it has
--- followed edits), else the stored line.
---@param repo config.review_store.Repo
---@param c config.review_store.Comment
local function current_line(repo, c)
	local buf = vim.fn.bufnr(vim.fs.joinpath(repo.root, c.file))
	if buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) then
		local pos = vim.api.nvim_buf_get_extmark_by_id(buf, ns, c.id, {})
		if pos[1] then
			return pos[1] + 1
		end
	end
	return c.line
end

local function agent_comments_to_quickfix()
	local repo = repo_for(vim.api.nvim_get_current_buf()) or store.repo(repo_root())
	if not repo then
		vim.notify("review: not inside a git worktree", vim.log.levels.WARN)
		return
	end
	local items = {}
	for _, c in ipairs(comments_of(repo)) do
		table.insert(items, {
			filename = vim.fs.joinpath(repo.root, c.file),
			lnum = current_line(repo, c),
			text = ("[%d] %s"):format(c.id, (c.summary:gsub("%s+", " "))),
		})
	end
	if #items == 0 then
		vim.notify("review: no agent comments in " .. repo.root, vim.log.levels.INFO)
		return
	end
	table.sort(items, function(a, b)
		if a.filename ~= b.filename then
			return a.filename < b.filename
		end
		return a.lnum < b.lnum
	end)
	vim.fn.setqflist({}, "r", { title = "agent review", items = items })
	vim.cmd.copen()
end

--- Resolve (delete) the comment on the cursor line. With several on one line,
--- ask which. No confirmation: resolving is the normal end of a comment, and
--- the summary is echoed so a wrong pick is noticed.
local function resolve_here()
	local buf = vim.api.nvim_get_current_buf()
	local repo = repo_for(buf)
	local row = vim.api.nvim_win_get_cursor(0)[1] - 1
	local marks = repo and vim.api.nvim_buf_get_extmarks(buf, ns, { row, 0 }, { row, -1 }, {}) or {}
	if #marks == 0 then
		vim.notify("review: no agent comment on this line", vim.log.levels.INFO)
		return
	end

	local by_id = {}
	for _, c in ipairs(comments_of(repo)) do
		by_id[c.id] = c
	end
	local here = vim.tbl_map(function(mark)
		return by_id[mark[1]]
	end, marks)

	local function resolve(c)
		if not c then
			return
		end
		store.remove(repo, { c.id })
		M.reload()
		vim.notify(("review: resolved [%d] %s"):format(c.id, c.summary))
	end

	if #here == 1 then
		resolve(here[1])
	else
		vim.ui.select(here, {
			prompt = "Resolve which comment?",
			format_item = function(c)
				return ("[%d] %s"):format(c.id, c.summary)
			end,
		}, resolve)
	end
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufFilePost" }, {
	group = vim.api.nvim_create_augroup("agent_review", { clear = true }),
	desc = "Show agent review comments",
	callback = function(ev)
		vim.b[ev.buf].agent_review_repo = nil
		render(ev.buf)
	end,
})
-- Buffers read before this module loaded (files on the command line, a
-- restored session) missed BufReadPost.
M.reload()

local command = vim.api.nvim_create_user_command

command("ReviewComments", agent_comments_to_quickfix, { desc = "Load agent review comments into quickfix" })
command("ReviewResolve", resolve_here, { desc = "Resolve the agent comment on this line" })
command("ReviewReload", M.reload, { desc = "Re-read agent review comments" })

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
map("n", "<leader>rq", "<cmd>ReviewComments<cr>", { desc = "Review: agent comments to quickfix" })
map("n", "<leader>rx", "<cmd>ReviewResolve<cr>", { desc = "Review: resolve agent comment here" })
map("n", "<leader>ro", function()
	require("mini.diff").toggle_overlay(0)
end, { desc = "Review: toggle inline diff overlay" })

return M
