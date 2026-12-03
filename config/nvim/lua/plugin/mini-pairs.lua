return {
  "nvim-mini/mini.pairs",
  version = false,
  event = "InsertEnter",
  opts = {},
  config = function(_, opts)
    require("mini.pairs").setup(opts)

    -- mini.pairs は setup 時点で <CR> / <BS> の imap が既にあると（バッファローカルでも）
    -- 自前のグローバルマップを作らない。InsertEnter で遅延ロードすると、最初に入った
    -- バッファ（picker の入力欄、blink.cmp が <CR> を張ったバッファ等）次第で作られず、
    -- 以後どのバッファでも括弧内の改行・削除が素の動作になる。blink.cmp の fallback は
    -- グローバルマップを呼ぶので、ここで必ず張っておく
    vim.keymap.set("i", "<CR>", "v:lua.MiniPairs.cr()", {
      expr = true,
      replace_keycodes = false,
      desc = "MiniPairs <CR>",
    })
    vim.keymap.set("i", "<BS>", "v:lua.MiniPairs.bs()", {
      expr = true,
      replace_keycodes = false,
      desc = "MiniPairs <BS>",
    })
  end,
}
