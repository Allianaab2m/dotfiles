{ config, ... }:
{
  # catppuccin の autoEnable が features を上書きするので delta だけ外す
  catppuccin.delta.enable = false;

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      # 構文の色は bat の beryl テーマ（bat.nix）から取る
      features = "beryl";
      side-by-side = true;
      # 折り返しより行番号つきで左右に並べるほうが読みやすい
      line-numbers = true;
    };
  };

  # 開発中の beryl.vim の clone の生成物を直接指す．scripts/build.lua で再生成すれば switch なしで反映される
  programs.git.includes = [
    {
      path = "${config.home.homeDirectory}/ghq/github.com/Allianaab2m/beryl.vim/extras/delta/beryl.gitconfig";
    }
  ];
}
