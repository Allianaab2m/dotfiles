vim.filetype.add({
	extension = {
		jax = "help",
		zon = "zig",
		mdx = "markdown",
		emel = "emela",
	},
	filename = {
		[".envrc"] = "sh",
		["tsconfig.json"] = "jsonc",
		["mdx"] = "markdown",
		-- buf の LSP（buf_ls）はこの filetype で設定ファイルも扱う。自動では判定されない
		["buf.yaml"] = "buf-config",
		["buf.gen.yaml"] = "buf-config",
		["buf.policy.yaml"] = "buf-config",
		["buf.lock"] = "buf-config",
	},
	pattern = {
		[".*/%.git/config"] = "gitconfig",
		[".*/%.git/.*%.conf"] = "gitconfig",
		[".*/git/config"] = "gitconfig",
		[".*/git/.*%.conf"] = "gitconfig",

		[".*/%.git/ignore"] = "gitignore",
		[".*/git/ignore"] = "gitignore",

		[".*/%.ssh/config"] = "sshconfig",

		[".*/%.ssh/.*%.conf"] = "sshconfig",
		[".*/ssh/.*%.conf"] = "sshconfig",

		[".*/env.development"] = "sh",
		[".*/env.production"] = "sh",
		[".*/env.staging"] = "sh",
		[".*/env.local"] = "sh",
		[".*/%.env%.local"] = "sh",
		[".*/%.env%.development"] = "sh",
		[".*/%.env%.production"] = "sh",
		[".*/%.env%.staging"] = "sh",

		[".*/Dockerfile.*"] = "dockerfile",
	},
})

-- Markdown のコードブロックは ```emel と拡張子で書くことが多いので emela パーサーに回す
vim.treesitter.language.register("emela", "emel")
-- buf の設定ファイルは中身が YAML
vim.treesitter.language.register("yaml", "buf-config")
