-- intellij-lsp.nvim (https://github.com/JetBrains/intellij-lsp.nvim)
--
-- kotlin.nvim + brew の kotlin-lsp (EAP 版 kotlin-server) からの置き換え。
-- サーバ (intellij-server) はプラグインが版と sha256 を固定してダウンロードする。
-- EAP 版のような使用期限は無い代わりに、30 日の試用後は IntelliJ IDEA Ultimate の
-- ライセンスが要る (:IntellijLspLicense)。
--
-- Kotlin の LSP はこれ 1 本。以前は kmp-lsp を併用していたが、遅い kotlin-lsp を補う役目が
-- 無くなったうえ、置き換え直後から panic で落ちるようになったので外した。
return {
	"JetBrains/intellij-lsp.nvim",
	cond = not is_vscode(),
	-- ft で遅延ロードすると、ソースを開く前に始まるはずのビルドファイルの import が走らない
	lazy = false,
	opts = {
		-- EULA / リージョン / 利用統計は初回起動時に聞かせる。同意は人間がその場で行う
		-- Java も扱えるが、いまは Kotlin だけを任せる
		filetypes = { "kotlin" },

		-- 補完は blink.cmp の lsp source に intellij を出す。このプラグインの組み込み補完
		-- (vim.lsp.completion) が 'completeopt' や <CR> を奪わないように、関係する既定を全部切る
		autotrigger = false,
		word_triggers = false,
		completeopt = false,
		enter_accepts_completion = false,

		-- 配色は catppuccin。catppuccin は UiEnter で読まれるので、setup 時点では
		-- colors_name が未設定で islands-dark が当たってしまう
		colorscheme = false,

		-- <leader>ci (herdr-agents) と衝突する。必要なものは ftplugin/kotlin.lua で <leader>k 配下に置く
		keymaps = false,
		-- nvim-dap を入れていない。有効のままだと <leader>b (Snacks) / <leader>rd (HunkDiff) を
		-- Kotlin バッファで上書きする
		run = false,
		debug = false,
	},
}
