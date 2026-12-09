{ config, pkgs, ... }:
{
  # beryl は開発中の clone の生成物を直接指す．scripts/build.lua で再生成すれば switch なしで反映される
  home.file.".claude/themes/beryl.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/ghq/github.com/Allianaab2m/beryl.vim/extras/claude-code/beryl.json";

  # 同梱の CA に加えて macOS のキーチェーンも信頼する
  home.sessionVariables.CLAUDE_CODE_CERT_STORE = "bundled,system";

  # コミットの Co-Authored-By・PR 本文の Generated with・セッションリンクをすべて付けない（v2.1.281 以降）
  dotfiles.claudeCode.settings.attribution = false;

  home.file.".claude/themes/catppuccin-mocha.json".text = builtins.toJSON {
    name = "Catppuccin Mocha";
    base = "dark";
    overrides = {
      claude = "#cba6f7";
      claudeShimmer = "#f5c2e7";
      text = "#cdd6f4";
      inverseText = "#1e1e2e";
      inactive = "#a6adc8";
      inactiveShimmer = "#bac2de";
      subtle = "#585b70";
      suggestion = "#b4befe";
      permission = "#b4befe";
      permissionShimmer = "#89b4fa";
      remember = "#89dceb";
      success = "#a6e3a1";
      error = "#f38ba8";
      warning = "#fab387";
      warningShimmer = "#f9e2af";
      merged = "#94e2d5";
      promptBorder = "#89b4fa";
      promptBorderShimmer = "#74c7ec";
      planMode = "#74c7ec";
      autoAccept = "#a6e3a1";
      bashBorder = "#fab387";
      ide = "#b4befe";
      fastMode = "#f9e2af";
      fastModeShimmer = "#f5e0dc";
      diffAdded = "#1e3a2a";
      diffRemoved = "#3a1e24";
      diffAddedDimmed = "#1b2d22";
      diffRemovedDimmed = "#2d1b1f";
      diffAddedWord = "#2a5a3a";
      diffRemovedWord = "#5a2a34";
      userMessageBackground = "#313244";
      userMessageBackgroundHover = "#3b3d54";
      messageActionsBackground = "#45475a";
      bashMessageBackgroundColor = "#2a2632";
      memoryBackgroundColor = "#1e2a2e";
      selectionBg = "#45475a";
      rate_limit_fill = "#cba6f7";
      rate_limit_empty = "#45475a";
      briefLabelYou = "#89b4fa";
      briefLabelClaude = "#cba6f7";
      red_FOR_SUBAGENTS_ONLY = "#f38ba8";
      blue_FOR_SUBAGENTS_ONLY = "#89b4fa";
      green_FOR_SUBAGENTS_ONLY = "#a6e3a1";
      yellow_FOR_SUBAGENTS_ONLY = "#f9e2af";
      purple_FOR_SUBAGENTS_ONLY = "#cba6f7";
      orange_FOR_SUBAGENTS_ONLY = "#fab387";
      pink_FOR_SUBAGENTS_ONLY = "#f5c2e7";
      cyan_FOR_SUBAGENTS_ONLY = "#94e2d5";
      rainbow_red = "#f38ba8";
      rainbow_red_shimmer = "#eba0ac";
      rainbow_orange = "#fab387";
      rainbow_orange_shimmer = "#f9e2af";
      rainbow_yellow = "#f9e2af";
      rainbow_yellow_shimmer = "#f5e0dc";
      rainbow_green = "#a6e3a1";
      rainbow_green_shimmer = "#94e2d5";
      rainbow_blue = "#89b4fa";
      rainbow_blue_shimmer = "#74c7ec";
      rainbow_indigo = "#7287fd";
      rainbow_indigo_shimmer = "#b4befe";
      rainbow_violet = "#cba6f7";
      rainbow_violet_shimmer = "#f5c2e7";
    };
  };
}
