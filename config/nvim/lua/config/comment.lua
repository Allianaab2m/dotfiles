local URL = "https://9vmxsdx624.execute-api.ap-northeast-1.amazonaws.com/api/comment"
local MAX_LENGTH = 200

local color = "#000000"

local function post(text)
	text = vim.trim(text or "")
	if text == "" then
		vim.notify("Comment is empty", vim.log.levels.WARN)
		return
	end
	if vim.fn.strchars(text) > MAX_LENGTH then
		vim.notify(("Comment is too long (%d > %d)"):format(vim.fn.strchars(text), MAX_LENGTH), vim.log.levels.ERROR)
		return
	end

	local cmd = {
		"curl",
		"-sS",
		"-X",
		"POST",
		URL,
		"-H",
		"Content-Type: application/json",
		"--data-binary",
		"@-",
		"-w",
		"\n%{http_code}",
		"--max-time",
		"10",
	}
	local body = vim.json.encode({ text = text, color = color })

	vim.system(cmd, { stdin = body, text = true }, function(res)
		vim.schedule(function()
			if res.code ~= 0 then
				vim.notify("curl failed: " .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
				return
			end
			local out = vim.split(vim.trim(res.stdout or ""), "\n")
			local status = table.remove(out)
			if status == "200" or status == "201" or status == "204" then
				vim.notify("Sent: " .. text)
				return
			end
			local ok, decoded = pcall(vim.json.decode, table.concat(out, "\n"))
			local reason = ok and type(decoded) == "table" and decoded.error or ("HTTP " .. status)
			vim.notify("Failed to post: " .. reason, vim.log.levels.ERROR)
		end)
	end)
end

vim.api.nvim_create_user_command("Comment", function(arg)
	if arg.args ~= "" then
		post(arg.args)
	elseif arg.range > 0 then
		post(table.concat(vim.api.nvim_buf_get_lines(0, arg.line1 - 1, arg.line2, false), "\n"))
	else
		vim.ui.input({ prompt = "Comment: " }, post)
	end
end, { desc = "Post a comment", nargs = "*", range = true })

vim.api.nvim_create_user_command("CommentColor", function(arg)
	if arg.args == "" then
		vim.print(color)
		return
	end
	local hex = arg.args:match("^#?(%x%x%x%x%x%x)$")
	if not hex then
		vim.notify("Expected #rrggbb: " .. arg.args, vim.log.levels.ERROR)
		return
	end
	color = "#" .. hex:lower()
end, {
	desc = "Get or set the comment color",
	nargs = "?",
	complete = function()
		return { "#000000", "#ffffff", "#ff0000", "#00ff00", "#0000ff", "#ffff00", "#ff00ff", "#00ffff" }
	end,
})
