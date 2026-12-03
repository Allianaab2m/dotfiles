-- buf.yaml など。filetype を buf-config にしたので、Vim 標準の yaml の設定は効かない。
-- ハイライトは yaml パーサー（lua/config/filetype.lua で登録）、インデントは yaml と同じにする
vim.treesitter.start()
vim.bo.expandtab = true
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2
vim.bo.commentstring = "# %s"
