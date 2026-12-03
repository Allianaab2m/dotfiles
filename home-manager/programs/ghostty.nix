{ config, pkgs, ... }:
let
  # 開発中の beryl.vim の clone を直接指す．scripts/build.lua で再生成すれば switch なしで反映される
  berylTheme = "${config.home.homeDirectory}/ghq/github.com/Allianaab2m/beryl.vim/extras/ghostty/beryl";
in
{
  # catppuccin の autoEnable が theme を上書きするので Ghostty だけ外す
  catppuccin.ghostty.enable = false;

  xdg.configFile."ghostty/themes/beryl".source = config.lib.file.mkOutOfStoreSymlink berylTheme;

  programs.ghostty = {
    enable = true;
    package = pkgs.brewCasks.ghostty;
    settings = {
      # 英数字とリガチャは Lilex．Lilex に無い日本語と emela のロゴ（U+100000）は PlemolJP で補う．
      # どちらも半角:全角が 3:5 なので幅が揃う
      font-family = [
        "\"Lilex Nerd Font Mono\""
        "\"PlemolJP35 Console NF\""
      ];
      font-feature = "calt, ss02, ss04, cv11, cv08";
      font-thicken = true;
      # セルの高さは先頭の Lilex で決まる（行高 1.30em）．PlemolJP 単体のとき（1.175em）の密度に戻す
      adjust-cell-height = "-10%";

      theme = "beryl";
      window-theme = "ghostty";

      background-opacity = 0.70;
      background-blur-radius = 20;

      macos-titlebar-style = "transparent";

      mouse-hide-while-typing = true;

      cursor-opacity = 0.7;
      cursor-style = "block";
      cursor-style-blink = false;
      shell-integration-features = "no-cursor";
      resize-overlay = "never";

      keybind = [
        "global:alt+shift+t=toggle_quick_terminal"
        # ⌘W の誤爆でウィンドウごと消えるのを防ぐ．閉じたいときはメニューか ⌘Q
        "super+w=unbind"
        # 透明だと delta などの文字が背景に溶けるので、読むときだけ不透明にする（macOS のみ）
        "super+shift+o=toggle_background_opacity"
      ];

      link-url = true;
      quick-terminal-size = "50%,1200px";
      macos-window-buttons = "hidden";
    };
  };
}
