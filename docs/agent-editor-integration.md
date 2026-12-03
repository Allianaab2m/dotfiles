# Neovim と Claude Code の連携

Claude Code を herdr で Neovim の隣のペインに開き、Neovim を中心に作業するための仕組み。2026-11-11 に整えた。

できること:

- Claude がファイルを編集すると、Neovim がそのファイルを開いて該当行に移る（追従）
- Claude が残したレビューコメントが、Neovim のコードの行の上に ghost text で出る
- `ctrl+h/j/k/l`（Neovim の中では `<C-w>h/j/k/l` も）で、Neovim のウィンドウと herdr のペインをまたいで移動できる

## 全体像

```
Ghostty ─ Karabiner は Ghostty の中では ctrl+hjkl を矢印に変えない
  └ herdr（ワークスペース）
      ├ Neovim ペイン  … ~/.cache/nvim/herdr-<workspace>.sock でソケットを公開（lua/config/herdr.lua）
      └ Claude ペイン  … Neovim の <leader>cc で開く（herdr-agents.nvim + claudecode.nvim）
                         env: NVIM_OPEN_SOCK / EDITOR=nvim-open を受け取る

Claude が編集
  └ PostToolUse hook: config/bin/claude-nvim-follow
      └ nvim --server <sock> --remote-expr → lua/config/agent_follow.lua の follow()

Claude がレビューコメントを書く
  └ config/bin/nvim-review add|apply
      ├ <git-dir>/agent-review.json に保存（lua/config/review_store.lua）
      └ ソケット経由で lua/config/review.lua の reload() を呼ぶ → 行の上に仮想行で表示
```

Neovim のソケットは次の順で探す。`nvim-open`・`claude-nvim-follow`・`nvim-review` のどれも同じ順番。

1. `$NVIM_OPEN_SOCK`（herdr-agents が Claude ペインに渡す。Claude を開いた Neovim に必ず届く）
2. `$NVIM`（Neovim の `:terminal` の中で動いているとき）
3. `~/.cache/nvim/herdr-$HERDR_WORKSPACE_ID.sock`（そのワークスペースで最初に起動した Neovim）

ソケットはワークスペースごとに分かれているので、別のワークスペースの Neovim に届くことはない。

## 1. 編集への追従

| 場所 | 役割 |
|---|---|
| `config/bin/claude-nvim-follow` | `PostToolUse`（`Edit\|MultiEdit\|Write`）の hook。stdin の JSON から、ファイルのパスと「新しい内容の最初の空でない行」を取り出して Neovim に送る |
| `config/nvim/lua/config/agent_follow.lua` | `follow()` で受け取り、`vim.schedule` で後から開く。ON/OFF の状態も持つ |
| `config/nvim/lua/plugin/herdr-agents.lua` | Claude ペインに `require("config.herdr").env()`（`NVIM_OPEN_SOCK` など）を渡す |
| `~/.claude/settings.json`（dotfiles の管理外） | `hooks.PostToolUse` に `claude-nvim-follow` を登録 |

操作:

- `<leader>ta`: 追従の ON/OFF。起動直後は ON
- ステータスライン: `Agent:ON` / `Agent:OFF`（herdr の外では何も出ない）

追従しない場面（どれも意図どおり）:

- Neovim の今のディレクトリの git ルート（git の外なら今のディレクトリ）より外のファイル。`~/.claude/` のメモリやスキルの編集で画面が切り替わらないようにするため
- 未保存の変更があるバッファ（警告だけ出す）
- 挿入モードの最中（再読み込みだけして、ウィンドウは切り替えない）
- 開く先の窓は、今の窓 → 直前の窓 → そのタブの編集用の窓の順に選ぶ。ターミナル・フロート・ファイラー・diff の窓は使わず、分割も作らない

既知の弱点:

- 行の検索は先頭から探して最初に一致した行に移る。`end` や `}` のような行は、前の方にある別の行に飛ぶことがある
- 行を消すだけの編集と `Write` では、カーソルは動かない

## 2. レビューコメント

| 場所 | 役割 |
|---|---|
| `config/bin/nvim-review` | エージェントが使う CLI（`nvim -l` で動く）。`add` / `apply`（stdin で一括）/ `list` / `resolve <id>` / `clear --yes` |
| `config/nvim/lua/config/review_store.lua` | 保存形式の読み書き。CLI と Neovim の両方がこれだけを使う |
| `config/nvim/lua/config/review.lua` | extmark の仮想行で表示する。extmark の id = コメントの id |
| `home-manager/programs/neovim.nix` | `~/.local/bin/nvim-review` へのリンク |

保存先は `<git-dir>/agent-review.json`。`.git` の中なのでコミットされない。linked worktree はそれぞれ別のファイルを持つ。Neovim が起動していなくても書ける。

操作（which-key の `<leader>r` = Review）:

- `<leader>rq`（`:ReviewComments`）: コメントを quickfix に一覧で出す
- `<leader>rx`（`:ReviewResolve`）: カーソル行のコメントを解決（削除）する。確認なしで、元に戻す手段はない
- `<leader>ro`: mini.diff のインライン diff の表示を切り替える
- `:ReviewReload`: ファイルから読み直す
- hunk の操作（`<leader>rd` / `rh` / `rf` / `rc`）は、差分全体を眺める用途にそのまま残している

既知の弱点:

- ロックが無いので、同時に書き込むと片方の追加が消えることがある
- 行番号は書いた時点のファイルのまま。Neovim で開いている間は編集に合わせて動くが、閉じている間にファイルが変わるとずれる

## 3. ペイン移動

| 場所 | 役割 |
|---|---|
| `config/nvim/lua/plugin/herdr-splits.lua` | `<C-h/j/k/l>`（ノーマル・ターミナル）と `<C-w>h/j/k/l`（ノーマルのみ）。Neovim のウィンドウの端まで来たら herdr のペインに移る |
| `~/.config/herdr/config.toml`（dotfiles の管理外） | `ctrl+h/j/k/l` → `herdr-splits.nav-*`。Neovim のペインならキーを Neovim に転送し、それ以外ならペインを移る |
| `~/.config/karabiner/karabiner.json`（dotfiles の管理外） | 「Left ctrl + hjkl to arrow keys Vim」の 4 つの変換に、`frontmost_application_unless` で `^com\.mitchellh\.ghostty$` を付けた |

Ghostty の中では `ctrl+h/j/k/l` は矢印キーにならない。その代わり、シェルの `ctrl+h`（Backspace）も herdr に取られる。Claude の入力欄でカーソルを動かすときは、矢印キーか `ctrl+b` / `ctrl+f` を使う。

`ctrl+w` は herdr の prefix にしていない。prefix にすると、どのペインでも単語削除が使えなくなり、Neovim の `<C-w>v` や `<C-w>c` なども herdr に取られるため。

## 4. 片付けたもの

- `sidekick.nvim` を削除した。Claude は Neovim の中のターミナルではなく、herdr の隣のペインで開く使い方に統一した
- `use-hunk` スキルは `use-nvim-review` に置き換えた（`~/.claude/skills/`、dotfiles の管理外）。`pair-programming` スキルの L4 のレビュー先も `nvim-review` に変えた

## 実装の中身

各ファイルの流れを関数ごとに説明し、その下に全文を折りたたんで載せる。全文は 2026-11-11 時点の写しなので、食い違ったら実ファイルが正しい。

### `config/bin/claude-nvim-follow`（追従の hook）

POSIX sh。Claude Code から hook として呼ばれ、**どんな場合も exit 0 で終わる**（hook が失敗すると Claude 側にエラーが出るため）。

1. `jq` と `nvim` が無ければ何もせず終わる
2. stdin の hook ペイロードを `jq -c` で `{file, text}` に変える
   - `text` は「新しい内容の最初の空でない行」。`Edit` は `tool_input.new_string`、`MultiEdit` は `tool_input.edits[0].new_string`、`Write` は無し
   - 編集の全文は送らない。Neovim は 1 行あれば場所を探せるので
3. JSON のオブジェクトはそのまま Vim script の辞書としても読める（文字列のエスケープの書き方が同じ）。なので `jq` の出力を `--remote-expr "v:lua.require'config.agent_follow'.follow(<JSON>)"` にそのまま埋め込み、Lua にはテーブルとして届く。シェル側でも Vim 側でもクォートの処理が要らない
4. ソケットを 3 つの候補の順に試し、最初に成功したところで止める。生きているかを先に確かめる呼び出しは省いている（失敗したら次へ進むだけ）

<details>
<summary>全文: <code>config/bin/claude-nvim-follow</code>（48 行）</summary>

```sh
#!/bin/sh
# claude-nvim-follow — Claude Code PostToolUse hook (Edit|MultiEdit|Write) that
# shows the edited file in the Neovim owning this herdr workspace. Does nothing
# when no such Neovim is reachable, so a bare `claude` is unaffected.
#
# stdin: the hook payload JSON (tool_name, tool_input.file_path, ...).
# Must always exit 0: a failing hook would surface as an error in Claude.
set -eu

command -v jq >/dev/null 2>&1 || exit 0
command -v nvim >/dev/null 2>&1 || exit 0

# Only the file and one line to search for travel to Neovim, never the whole
# edit: the first non-blank line of the new text (the first edit for
# MultiEdit). Write and pure deletions carry no text, so the cursor stays put.
#
# jq -c prints a JSON object, and a JSON object is also a valid Vim script
# dict literal (same string escapes), so it goes into --remote-expr as is and
# arrives in Lua as a table. No shell or Vim quoting is involved.
target=$(jq -c '
	(if .tool_name == "MultiEdit" then .tool_input.edits[0].new_string
	 elif .tool_name == "Edit" then .tool_input.new_string
	 else null end) as $new
	| {
		file: .tool_input.file_path,
		text: (($new // "") | split("\n") | map(gsub("^\\s+|\\s+$"; "")) | map(select(. != "")) | first)
	}
	| select(.file != null)
	| if .text == null then del(.text) else . end
' 2>/dev/null) || exit 0
[ -n "$target" ] || exit 0

# Same order as config/bin/nvim-open: the socket handed to the agent pane by
# herdr-agents (lua/plugin/herdr-agents.lua), then a parent Neovim when Claude
# runs in its :terminal, then whichever instance owns this herdr workspace.
cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/nvim
for sock in \
	"${NVIM_OPEN_SOCK:-}" \
	"${NVIM:-}" \
	"$cache_dir/herdr-${HERDR_WORKSPACE_ID:-}.sock"; do
	[ -n "$sock" ] && [ -S "$sock" ] || continue
	# A stale socket file fails to connect right away; move on to the next one.
	if nvim --server "$sock" --remote-expr "v:lua.require'config.agent_follow'.follow($target)" >/dev/null 2>&1; then
		break
	fi
done

exit 0
```

</details>

### `config/nvim/lua/config/agent_follow.lua`（追従の受け口）

| 関数 | やること |
|---|---|
| `reachable()` | herdr の中か（`require("config.herdr").enabled`）。外なら追従は成り立たない |
| `M.active()` | ON かつ `reachable()` |
| `M.toggle()` | ON/OFF を切り替えて通知し、ステータスラインを描き直す。状態はモジュールの中の変数 `enabled` だけで持つ（ファイルや `vim.g` は使わない） |
| `M.status()` | `Agent:ON` / `Agent:OFF`。herdr の外では空文字 |
| `editable(win)` | 編集用の窓か。フロート・diff・`buftype` が空でない窓（ターミナル、ファイラー、プロンプト）は除く |
| `target_window()` | 今の窓 → 直前の窓（`winnr("#")`）→ そのタブの最初の編集用の窓。見つからなければ nil（分割は作らない） |
| `in_project(file)` | Neovim の今のディレクトリの git ルート（無ければ今のディレクトリ）の下か。シンボリックリンクは両方で解決してから `vim.fs.relpath` で比べる |
| `show(target)` | 実際に開く本体（下の順） |
| `M.follow(target)` | hook からの入口。引数を確かめ、`vim.schedule(show)` で後回しにしてすぐ戻る（hook はこの呼び出しを待ち、Claude は hook を待つため） |

`show()` の順番:

1. ファイルが無い、またはプロジェクトの外 → 何もしない（通知も出さない）
2. 読み込み済みで未保存の変更がある → 警告を出して終わる（再読み込みすると変更を捨てるか、W12 の確認で止まるため）
3. 読み込み済みなら `:checktime` でディスクの変更を反映する
4. ノーマルモードでなければここで終わる（打っている文字が別のファイルに入らないように）
5. `target_window()` の窓の中で（`nvim_win_call`。カーソルのある窓は動かさない）、読み込み済みなら `nvim_win_set_buf`、まだなら `:edit` する
6. `line` があればその行へ、`text` があれば `\V`（文字列としてそのまま）で先頭から検索して移る。最後に `zz`

<details>
<summary>全文: <code>config/nvim/lua/config/agent_follow.lua</code>（163 行）</summary>

```lua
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
```

</details>

### `config/nvim/lua/config/review_store.lua`（コメントの保存形式）

CLI と Neovim の両方がこのモジュールだけを通してファイルを読み書きする。保存形式はファイル冒頭のコメントにある JSON（`version: 1` と `comments` の配列）。

| 関数 | やること |
|---|---|
| `M.repo(dir)` | `git rev-parse --show-toplevel --absolute-git-dir` で worktree のルートと git dir を求め、保存先のパスを決める。git の外なら nil |
| `M.read(repo)` | ファイルが無い・空なら空の配列。壊れていたらエラー（壊れたファイルを黙って上書きしないため） |
| `M.write(repo, comments)` | `<path>.<pid>.tmp` に書いてから rename。読む側が半端なファイルを見ることはない。ロックは無い |
| `M.relative(repo, file, cwd)` | 絶対パスでも cwd からの相対パスでも受け、worktree ルートからの相対パスにする。外なら nil |
| `M.add(repo, new, cwd)` | 今ある最大の id + 1 から順に振り、`file` / `line` / `summary` を確かめて（空や範囲外はエラー）、`created_at` を付けて追記する |
| `M.remove(repo, ids)` | id で消す。消した件数を返す |
| `M.clear(repo, file?)` | 全部、または 1 ファイル分を消す |

エラーは `error(msg, 0)` で投げ、CLI のメッセージに Lua のファイル名と行番号が付かないようにしている。

<details>
<summary>全文: <code>config/nvim/lua/config/review_store.lua</code>（201 行）</summary>

```lua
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
```

</details>

### `config/bin/nvim-review`（エージェント向けの CLI）

shebang は `#!/usr/bin/env -S nvim -l`。`nvim -l` はユーザー設定を読まずに 30ms ほどで起動し、`vim.json` や `vim.fs` が使える。

1. 自分の実体のパス（`~/.local/bin` のリンクを解決したもの）から `config/nvim/lua` を求めて `package.path` に足し、`config.review_store` を読み込む
2. 引数を解釈する。`--json` と `--yes` だけは値を取らないフラグで、それ以外の `--x` は次の引数を値にする
3. `--repo`（無ければ今のディレクトリ）から `store.repo()` を求める。git の外ならエラー
4. サブコマンドを実行する。書き込むもの（`add` / `apply` / `resolve` / `clear`）は、そのあと `notify_nvim()` を呼ぶ
5. `notify_nvim()` は 3 つの候補のソケットに `sockconnect` し、`nvim_exec_lua` で `require('config.review').reload()` を呼ぶ。Neovim に届かなくても黙って終わる（コメントはもう保存してあるので）
6. 結果は JSON で stdout に出す。`list` だけは既定が `file:line: [id] summary` 形式（`:cfile` でも読める）

<details>
<summary>全文: <code>config/bin/nvim-review</code>（165 行）</summary>

```lua
#!/usr/bin/env -S nvim -l
-- nvim-review — leave review comments that show up in Neovim as ghost text.
--
-- The agent-facing replacement for `hunk session comment *`. Comments live in
-- <git-dir>/agent-review.json (format: config/nvim/lua/config/review_store.lua)
-- and do not need Neovim running; when a Neovim is reachable it is told to
-- redraw them at once.
--
-- Usage:
--   nvim-review add --file <path> --line <n> --summary <text> [--rationale <text>] [--author <name>]
--   nvim-review apply            (stdin: {"comments":[{"file","line","summary","rationale"?,"author"?}]})
--   nvim-review list [--file <path>] [--json]
--   nvim-review resolve <id>...
--   nvim-review clear [--file <path>] --yes
-- Common: [--repo <dir>] (default: the current directory)
--
-- Runs under `nvim -l`: no user config is loaded, so the store module is found
-- next to this script in the dotfiles checkout.

local script = vim.uv.fs_realpath(arg[0]) or arg[0]
local lua_dir = vim.fs.joinpath(vim.fs.dirname(vim.fs.dirname(script)), "nvim", "lua")
package.path = lua_dir .. "/?.lua;" .. package.path
local store = require("config.review_store")

local function die(msg)
	io.stderr:write("nvim-review: " .. msg .. "\n")
	os.exit(1)
end

local function usage()
	die("usage: nvim-review {add|apply|list|resolve|clear} [options] (see the header of this script)")
end

-- Flags take one value except the booleans below; everything else is positional.
local BOOLEAN = { json = true, yes = true }

local function parse(argv)
	local flags, positional = {}, {}
	local i = 1
	while i <= #argv do
		local a = argv[i]
		local name = a:match("^%-%-(.+)$")
		if name and BOOLEAN[name] then
			flags[name] = true
		elseif name then
			i = i + 1
			if argv[i] == nil then
				die("--" .. name .. " needs a value")
			end
			flags[name] = argv[i]
		else
			table.insert(positional, a)
		end
		i = i + 1
	end
	return flags, positional
end

local argv = {}
for i = 1, #arg do
	argv[i] = arg[i]
end
local sub = table.remove(argv, 1)
if not sub then
	usage()
end
local flags, positional = parse(argv)

local cwd = assert(vim.uv.cwd())
local repo = store.repo(flags.repo or cwd)
if not repo then
	die("not inside a git worktree: " .. (flags.repo or cwd))
end

-- Tell a running Neovim to redraw. Same socket order as config/bin/nvim-open
-- and config/bin/claude-nvim-follow; silent when none is reachable, since the
-- comments are already on disk and Neovim reads them when it opens the file.
local function notify_nvim()
	local candidates = {
		os.getenv("NVIM_OPEN_SOCK"),
		os.getenv("NVIM"),
		vim.fs.joinpath(
			os.getenv("XDG_CACHE_HOME") or vim.fs.joinpath(assert(os.getenv("HOME")), ".cache"),
			"nvim",
			("herdr-%s.sock"):format(os.getenv("HERDR_WORKSPACE_ID") or "")
		),
	}
	for _, sock in ipairs(candidates) do
		if sock and sock ~= "" and vim.uv.fs_stat(sock) then
			local ok, chan = pcall(vim.fn.sockconnect, "pipe", sock, { rpc = true })
			if ok and chan and chan > 0 then
				pcall(
					vim.rpcrequest,
					chan,
					"nvim_exec_lua",
					"local ok, r = pcall(require, 'config.review') if ok and r.reload then r.reload() end",
					{}
				)
				vim.fn.chanclose(chan)
				return
			end
		end
	end
end

local function print_json(value)
	io.stdout:write(vim.json.encode(value), "\n")
end

local ok, err = pcall(function()
	if sub == "add" then
		local added = store.add(repo, {
			{
				file = flags.file,
				line = flags.line,
				summary = flags.summary,
				rationale = flags.rationale,
				author = flags.author,
			},
		}, cwd)
		notify_nvim()
		print_json({ added = added })
	elseif sub == "apply" then
		local decoded = vim.json.decode(io.stdin:read("*a"), { luanil = { object = true, array = true } })
		if type(decoded) ~= "table" or type(decoded.comments) ~= "table" then
			die('apply expects {"comments":[...]} on stdin')
		end
		local added = store.add(repo, decoded.comments, cwd)
		notify_nvim()
		print_json({ added = added })
	elseif sub == "list" then
		local file = flags.file and store.relative(repo, flags.file, cwd)
		local comments = vim.tbl_filter(function(c)
			return not file or c.file == file
		end, store.read(repo))
		if flags.json then
			print_json({ repo = repo.root, comments = comments })
		else
			-- file:line: text, so the output also works with :cfile / errorformat.
			for _, c in ipairs(comments) do
				io.stdout:write(("%s:%d: [%d] %s\n"):format(c.file, c.line, c.id, (c.summary:gsub("%s+", " "))))
			end
		end
	elseif sub == "resolve" then
		if #positional == 0 then
			die("resolve needs at least one comment id")
		end
		local removed = store.remove(repo, positional)
		notify_nvim()
		print_json({ removed = removed })
	elseif sub == "clear" then
		if not flags.yes then
			die("clear deletes comments; pass --yes")
		end
		local file = flags.file and store.relative(repo, flags.file, cwd)
		local removed = store.clear(repo, file)
		notify_nvim()
		print_json({ removed = removed })
	else
		usage()
	end
end)
if not ok then
	die(tostring(err))
end
```

</details>

### `config/nvim/lua/config/review.lua`（表示と解決）

前半は以前からある hunk / tuicr の連携で、後半の「Agent review comments」の節が今回足した部分。

| 関数 | やること |
|---|---|
| `repo_for(buf)` | バッファの worktree を求め、`vim.b.agent_review_repo` に覚えておく。普通のチェックアウト（`.git` がディレクトリ）なら git を呼ばずに決め、linked worktree（`.git` がファイル）だけ `store.repo()` を呼ぶ |
| `comments_of(repo)` | git dir ごとにコメントをキャッシュする。読み込みに失敗したら通知して空にする |
| `virt_lines(c)` | 1 行目に `[id] summary`（`DiagnosticVirtualTextInfo`）、2 行目以降に `rationale`（`Comment`）の仮想行を作る |
| `render(buf)` | 名前空間 `agent_review` をいったん消し、そのファイルのコメントを extmark で置く。extmark の id = コメントの id、`virt_lines_above`、サインは `▍`。行がファイルより後ろなら最終行に寄せる |
| `M.reload()` | キャッシュを捨て、読み込み済みの全バッファを描き直す。`nvim-review` が RPC で呼ぶ |
| `current_line(repo, c)` | バッファが読み込み済みなら extmark の今の位置、そうでなければ保存された行 |
| `agent_comments_to_quickfix()` | 今のバッファの worktree（無ければ今のディレクトリ）のコメントを、ファイル名と行番号の順に quickfix に入れる |
| `resolve_here()` | カーソル行の extmark を集め、1 件ならそのまま、複数なら `vim.ui.select` で選んで `store.remove()` → `M.reload()`。消した本文を通知する |

`BufReadPost` / `BufFilePost` の autocmd でバッファごとに描き、モジュールを読み込んだときにも一度 `M.reload()` を呼ぶ（コマンドラインで渡したファイルなど、先に開かれたバッファの分）。

<details>
<summary>全文: <code>config/nvim/lua/config/review.lua</code>（339 行）</summary>

```lua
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
```

</details>

### 既存ファイルへの小さな変更

全文は載せず、何を足したかだけを書く。

- `config/nvim/lua/plugin/herdr-agents.lua`: `opts` を関数にして、`claude.opts.env = require("config.herdr").env()` を渡す。関数にしたのは、`config.herdr` を読み込むのをプラグインが読み込まれるときまで遅らせるため
- `config/nvim/lua/plugin/herdr-splits.lua`: `keys` に `<C-w>h/j/k/l`（ノーマルモードだけ）を追加。中身は `<C-h/j/k/l>` と同じ `move_cursor_*`
- `config/nvim/lua/config/keymaps.lua`: `<leader>ta` → `require("config.agent_follow").toggle()`
- `config/nvim/lua/plugin/lualine.lua`: `lualine_x` の先頭に `require("config.agent_follow").status()` を返す関数
- `config/nvim/lua/plugin/which-key.lua`: `<leader>a`（sidekick）を消し、`<leader>r` = Review と `<leader>t` = Toggle を追加
- `config/nvim/lua/config/init.lua`: `require("config.agent_follow")` を追加
- `home-manager/programs/neovim.nix`: `home.file.".local/bin/nvim-review"`

## 新しいマシンで再現するとき

dotfiles の `nh darwin switch` で入るもの以外に、次の 4 つを手で設定する。

1. **`~/.claude/settings.json`**: `hooks.PostToolUse` の `Edit|Write|MultiEdit` に追加する
   ```json
   { "type": "command", "command": "<dotfiles>/config/bin/claude-nvim-follow", "timeout": 5 }
   ```
2. **herdr**: `herdr plugin install lmilojevicc/herdr-splits.nvim` を実行し、`config.toml` に `ctrl+h/j/k/l` → `herdr-splits.nav-left/down/up/right` の `[[keys.command]]` を足す。足したら `herdr server reload-config`
3. **Karabiner**: ctrl+hjkl を矢印に変えるルールを入れているなら、Ghostty を `frontmost_application_unless` で外す
4. **スキル**: `~/.claude/skills/use-nvim-review/` を置く

## うまく動かないとき

- **追従しない**: Neovim のステータスラインが `Agent:ON` か。`~/.cache/nvim/herdr-<workspace>.sock` があるか。Claude のペインで `echo $NVIM_OPEN_SOCK` が Neovim のソケットを指しているか（`<leader>cc` 以外で開いた Claude には無い。その場合は 3 番目の経路で探す）。編集したファイルが Neovim の git ルートの中か
- **ペイン移動のキーが効かない**: まず Karabiner などのキー変換を疑う。今回は Karabiner が `ctrl+hjkl` を矢印に変えていて、herdr に一度も届いていなかった。herdr にキーが届いてアクションが呼ばれたかは `herdr plugin log list` で分かる（呼ばれていなければ、herdr より手前でキーが消えている）
- **herdr の設定を変えた**: `herdr config check` で検査し、`herdr server reload-config` で読み直す
