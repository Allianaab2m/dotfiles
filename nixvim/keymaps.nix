# 値だけのキーマップ．処理や条件が付くものは lua/dotfiles/keymaps.lua，
# プラグインを呼ぶものは plugins/ のそれぞれの定義に置く
let
  map = mode: key: action: desc: {
    inherit mode key action;
    options.desc = desc;
  };
  n = map "n";
  x = map "x";
  t = map "t";
  nx = map [
    "n"
    "x"
  ];
  # which-key に出さない
  hidden =
    mode: action: key:
    map mode key action "which_key_ignore";
in
{
  keymaps = [
    (n "<leader>q" "<cmd>tabclose<cr>" "Close Tab")

    # Swap :, ;
    (n ";" ":" "Command Line")
    (n ":" ";" "Repeat Last f/t")

    # Follow Claude's edits in this Neovim (config/agent_follow.lua)
    (n "<leader>ta" {
      __raw = ''function() require("config.agent_follow").toggle() end'';
    } "Toggle Agent Follow")

    (n "gH" "H" "Go to Top of Window")
    (n "gM" "M" "Go to Middle of Window")
    (n "gL" "L" "Go to Bottom of Window")

    (n "H" "<cmd>bprev<cr>" "Previous Buffer")
    (n "L" "<cmd>bnext<cr>" "Next Buffer")

    (n "ss" "<cmd>split<cr>" "Split Window Below")
    (n "sv" "<cmd>vsplit<cr>" "Split Window Right")

    (t "<esc><esc>" "<c-\\><c-n>" "Exit Terminal Mode")
    (t "<C-/>" "<cmd>close<cr>" "Hide Terminal")
    (hidden "t" "<cmd>close<cr>" "<c-_>")

    # delete w/o yank
    (nx "x" ''"_x'' "Delete Char (No Yank)")
    (nx "X" ''"_d$'' "Delete to End of Line (No Yank)")

    (nx "<leader>x" { __raw = "vim.cmd.cclose"; } "Close Quickfix")
    (n "U" "<C-r>" "Redo")
    (n "M" "%" "Go to Matching Bracket")
    (x "y" "mzy`z" "Yank (Keep Cursor Position)")

    (x "<" "<gv" "Indent Left (Keep Selection)")
    (x ">" ">gv" "Indent Right (Keep Selection)")
  ]
  # S は flash が使うので無効化しない
  ++ [ (hidden [ "n" "x" ] "<Nop>" "s") ]
  ++ builtins.map (hidden "n" "<Nop>") [
    "gh"
    "gj"
    "gk"
    "gl"
  ]
  ++ builtins.map (hidden "i" "<Esc>") [
    "jj"
    "JJ"
    "jk"
    "JK"
  ]
  # a operator => 2i
  # https://zenn.dev/vim_jp/articles/2024-06-05-vim-middle-class-features
  ++ builtins.map (quote: map [ "x" "o" ] "a${quote}" "2i${quote}" "Around ${quote} (Inner x2)") [
    "\""
    "'"
    "`"
  ];
}
