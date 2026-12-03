-- IntelliJ style `// language=<lang>` markers on string literals.
--
--   // language=SQL
--   val sql = """
--       SELECT * FROM users
--   """.trimIndent()
--
-- Registered here rather than in the nvim-treesitter spec because ftplugin
-- files run before lazy loads plugins, and an unknown predicate aborts
-- highlighting. Used by after/queries/kotlin/injections.scm.

local COMMENTS = {
	line_comment = true,
	multiline_comment = true,
}

-- Nodes whose named children are statements / declarations / arguments.
-- A non-comment sibling inside one of these sits between us and the marker,
-- so the marker belongs to that sibling and not to us.
local CONTAINERS = {
	class_body = true,
	control_structure_body = true,
	enum_class_body = true,
	function_body = true,
	source_file = true,
	statements = true,
	value_arguments = true,
}

-- Never look for a marker outside the enclosing declaration: a comment in
-- front of a whole function must not tag every string inside it.
local BOUNDARIES = {
	class_declaration = true,
	function_declaration = true,
	object_declaration = true,
	source_file = true,
}

--- @param text string
--- @return string?
local function marker_language(text)
	return text:lower():match("language%s*=%s*([%w_+#-]+)")
end

--- Walk outwards from `node` looking for the marker comment that governs it.
--- @param node TSNode
--- @param source integer|string
--- @param lang string lowercased language name, e.g. "sql"
--- @return boolean
local function tagged_with(node, source, lang)
	local current = node ---@type TSNode?

	while current do
		if BOUNDARIES[current:type()] then
			return false
		end

		local prev = current:prev_named_sibling()
		while prev and COMMENTS[prev:type()] do
			local text = vim.treesitter.get_node_text(prev, source)
			if text and marker_language(text) == lang then
				return true
			end
			prev = prev:prev_named_sibling()
		end

		local parent = current:parent()
		if prev and parent and CONTAINERS[parent:type()] then
			return false
		end
		current = parent
	end

	return false
end

--- `(#has-language-comment? @capture "sql")`
vim.treesitter.query.add_predicate("has-language-comment?", function(match, _, source, predicate)
	local nodes = match[predicate[2]]
	if not nodes or #nodes == 0 then
		return false
	end

	local lang = tostring(predicate[3]):lower()
	for _, node in ipairs(nodes) do
		if tagged_with(node, source, lang) then
			return true
		end
	end

	return false
end, { force = true })
