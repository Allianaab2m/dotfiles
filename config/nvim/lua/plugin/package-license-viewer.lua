-- package.json / Cargo.toml / moon.mod / Pome.toml などの依存の行末にライセンスを出す。
-- 言語サーバーは，対応ファイルを初めて開いたときと更新後に，プラグイン自身が npm でビルドする
return {
	"otnc/package-license-viewer",
	cond = not is_vscode(),
	-- プラグインは BufReadPost で attach するので，その前に読み込む
	event = { "BufReadPre", "BufNewFile" },
}
