{ config, ... }:
{
  # switch や更新は nh で行う．flake を設定しておくと NH_FLAKE が入り，
  # どのディレクトリからでも `nh darwin switch` で済む．
  programs.nh = {
    enable = true;
    flake = "${config.users.users.${config.system.primaryUser}.home}/dotfiles";

    # brew-nix の cask は版ごとに数百 MB あり，古い世代が古い版を抱えたままになる．
    # システムと HM の世代，direnv の gcroot を定期的に捨てて /nix/store を抑える．
    clean = {
      enable = true;
      extraArgs = "--keep-since 14d --keep 3";
    };
  };
}
