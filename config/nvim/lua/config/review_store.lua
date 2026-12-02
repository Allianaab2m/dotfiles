-- Agent review comments, stored per git worktree. Shared by Neovim
-- (lua/config/review.lua) and the CLI agents call (config/bin/nvim-review), so
-- there is exactly one reader/writer of the file format.
--
-- File: <git-dir>/agent-review.json, i.e. inside .git, never committed. A
-- linked worktree has its own git dir, hence its own comments.
--
-- {
--   "version": 1,
--   "comments": [
--     { "id": 3, "file": "src/a.lua", "line": 12, "summary": "...",
--       "rationale": "...", "author": "claude", "created_at": "2026-11-11T09:00:00Z" }
--   ]
-- }
--
-- `file` is relative to the worktree root; `line` is 1-based in the file as it
-- was when the comment was written. Comments are not re-anchored when the file
-- changes later: Neovim tracks them with extmarks while the buffer is open.

local M = {}

local FILE_NAME = "agent-review.json"
local VERSION = 1

---@class config.review_store.Comment
---@field id integer
---@field file string worktree-relative
---@field line integer
---@field summary string
---@field rationale? string
---@field author? string
---@field created_at? string

---@class config.review_store.Repo
---@field root string worktree root
---@field git_dir string absolute
---@field path string the JSON file

--- Locate the worktree containing `dir`. nil outside git.
---@param dir string
---@return config.review_store.Repo?
function M.repo(dir)
	local out = vim.system({ "git", "-C", dir, "rev-parse", "--show-toplevel", "--absolute-git-dir" }, { text = true })
		:wait()
	if out.code ~= 0 then
		return nil
	end
	local root, git_dir = (out.stdout or ""):match("^([^\n]+)\n([^\n]+)")
	if not root then
		return nil
	end
	return { root = root, git_dir = git_dir, path = vim.fs.joinpath(git_dir, FILE_NAME) }
end

--- All comments of `repo`, in file order. A missing file is an empty list; a
--- corrupt one is an error, so a bad write is never silently overwritten.
---@param repo config.review_store.Repo
---@return config.review_store.Comment[]
function M.read(repo)
	local fd = io.open(repo.path, "r")
	if not fd then
		return {}
	end
	local raw = fd:read("*a")
	fd:close()
	if vim.trim(raw) == "" then
		return {}
	end
	local ok, decoded = pcall(vim.json.decode, raw, { luanil = { object = true, array = true } })
	if not ok or type(decoded) ~= "table" or type(decoded.comments) ~= "table" then
		error(("review_store: %s is not a valid comment file"):format(repo.path), 0)
	end
	return decoded.comments
end

--- Replace the whole list. Written to a temp file and renamed, so a reader
--- never sees half a file. Two writers racing can still lose one update; agents
--- add comments in one batch at the end of a task, so that is accepted.
---@param repo config.review_store.Repo
---@param comments config.review_store.Comment[]
function M.write(repo, comments)
	local tmp = ("%s.%d.tmp"):format(repo.path, vim.uv.os_getpid())
	local fd = assert(io.open(tmp, "w"))
	fd:write(vim.json.encode({ version = VERSION, comments = comments }))
	fd:close()
	assert(vim.uv.fs_rename(tmp, repo.path))
end

--- `file` as stored: relative to the worktree root. Accepts absolute paths and
--- paths relative to `cwd`.
---@param repo config.review_store.Repo
---@param file string
---@param cwd? string
---@return string? relative nil when the file is outside the worktree
function M.relative(repo, file, cwd)
	local abs = vim.fs.normalize(file)
	if not vim.startswith(abs, "/") then
		abs = vim.fs.normalize(vim.fs.joinpath(cwd or vim.uv.cwd(), file))
	end
	-- Resolve symlinks on both sides (macOS /tmp -> /private/tmp) when possible.
	local real_root = vim.uv.fs_realpath(repo.root) or repo.root
	local real_abs = vim.uv.fs_realpath(abs) or abs
	return vim.fs.relpath(real_root, real_abs)
end

---@class config.review_store.NewComment
---@field file string
---@field line integer
---@field summary string
---@field rationale? string
---@field author? string

--- Append comments, assigning ids. Returns the stored records.
---@param repo config.review_store.Repo
---@param new config.review_store.NewComment[]
---@param cwd? string base for relative `file`
---@return config.review_store.Comment[]
function M.add(repo, new, cwd)
	local comments = M.read(repo)
	local next_id = 1
	for _, c in ipairs(comments) do
		next_id = math.max(next_id, (tonumber(c.id) or 0) + 1)
	end

	local added = {}
	local now = os.date("!%Y-%m-%dT%H:%M:%SZ")
	for _, n in ipairs(new) do
		local file = type(n.file) == "string" and M.relative(repo, n.file, cwd) or nil
		local line = tonumber(n.line)
		if not file then
			error(("review_store: %s is not inside %s"):format(tostring(n.file), repo.root), 0)
		end
		if not line or line < 1 then
			error(("review_store: invalid line %s for %s"):format(tostring(n.line), file), 0)
		end
		if type(n.summary) ~= "string" or vim.trim(n.summary) == "" then
			error(("review_store: empty summary for %s:%d"):format(file, line), 0)
		end
		local record = {
			id = next_id,
			file = file,
			line = math.floor(line),
			summary = n.summary,
			rationale = n.rationale,
			author = n.author,
			created_at = now,
		}
		next_id = next_id + 1
		table.insert(comments, record)
		table.insert(added, record)
	end

	M.write(repo, comments)
	return added
end

--- Drop comments by id. Returns how many were removed.
---@param repo config.review_store.Repo
---@param ids integer[]
---@return integer
function M.remove(repo, ids)
	local drop = {}
	for _, id in ipairs(ids) do
		drop[tonumber(id) or -1] = true
	end
	local kept, removed = {}, 0
	for _, c in ipairs(M.read(repo)) do
		if drop[tonumber(c.id)] then
			removed = removed + 1
		else
			table.insert(kept, c)
		end
	end
	if removed > 0 then
		M.write(repo, kept)
	end
	return removed
end

--- Drop every comment, or only those on `file` (worktree-relative).
---@param repo config.review_store.Repo
---@param file? string
---@return integer removed
function M.clear(repo, file)
	local comments = M.read(repo)
	local kept = {}
	if file then
		for _, c in ipairs(comments) do
			if c.file ~= file then
				table.insert(kept, c)
			end
		end
	end
	local removed = #comments - #kept
	if removed > 0 then
		M.write(repo, kept)
	end
	return removed
end

return M
