{
  # パッケージの導入と gh extension への登録はモジュールが両方やる（gh dash で起動）
  programs.gh-dash = {
    enable = true;
    # gh-dash は diff を GH_PAGER 経由で開く。未設定だと $PAGER (less) に落ちるので delta を指定する
    # delta の見た目は git config 側（catppuccin-mocha）をそのまま読む
    settings.pager.diff = "delta";
  };
}
