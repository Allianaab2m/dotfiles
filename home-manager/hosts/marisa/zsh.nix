{ config, ... }:
let
  home = config.home.homeDirectory;
in
{
  home.sessionVariables.PNPM_HOME = "${home}/Library/pnpm";

  # Nix で入れていない言語ツールやインストーラ経由のコマンド
  home.sessionPath = [
    "${home}/.elan/bin"
    "${home}/.emela/bin"
    "${home}/.opencode/bin"
    "${home}/.moon/bin"
    "${home}/Library/pnpm"
    "${home}/Library/Android/sdk/platform-tools"
  ];
}
