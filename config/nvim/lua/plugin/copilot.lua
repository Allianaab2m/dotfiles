return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  event = "InsertEnter",
  opts = {
    -- 候補は blink-cmp-copilot 経由で blink.cmp の補完メニューに出す。
    -- copilot 自身の ghost text / panel を有効にすると <Tab> と ghost text が
    -- blink.cmp と二重になるため無効化する。
    suggestion = { enabled = false },
    panel = { enabled = false },
  },
}
