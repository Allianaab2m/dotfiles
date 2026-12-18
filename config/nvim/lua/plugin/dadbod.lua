-- SQL をバッファから DB に流して結果を見る。補完・診断は postgres_lsp に任せるので
-- vim-dadbod-completion は入れない。
-- 接続先は :DBUIAddConnection で登録する（~/.local/share/db_ui/connections.json に保存され、dotfiles には載らない）
--@type LazySpec
return {
  "kristijanhusak/vim-dadbod-ui",
  cond = not is_vscode(),
  dependencies = {
    "tpope/vim-dadbod",
  },
  cmd = {
    "DBUI",
    "DBUIToggle",
    "DBUIAddConnection",
    "DBUIFindBuffer",
  },
  keys = {
    { "<leader>D", "<cmd>DBUIToggle<cr>", desc = "toggle DB UI" },
  },
  init = function()
    vim.g.db_ui_use_nerd_fonts = 1
    -- 保存時にクエリを流さない。実行は <leader>S（dadbod-ui の既定）で明示的に行う
    vim.g.db_ui_execute_on_save = 0
  end,
}
