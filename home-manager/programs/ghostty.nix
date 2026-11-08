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
      font-family = "\"PlemolJP35 Console NF\"";
      font-feature = "calt, ss02, ss04, cv11, cv08";
      font-thicken = true;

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
      ];

      link-url = true;
      quick-terminal-size = "50%,1200px";
      macos-window-buttons = "hidden";
    };
  };
}
