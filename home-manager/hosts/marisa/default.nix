# Marisa - Apple M3 MacBook Air 13"
{ config, pkgs, ... }:
let
  home = config.home.homeDirectory;
in
{
  imports = [
    ./cask.nix
    ./git.nix
    ./zsh.nix
  ];

  home.packages = with pkgs; [
    jdk21
    ibm-plex
  ];

  home.activation = {
    updateLinks = ''
      export ROOT="${home}/dotfiles"
      ln -snf "$ROOT/config/atcoder-cli-nodejs" "${home}/.config/"
      ln -sf "${pkgs.jdk21}/Library/Java/JavaVirtualMachines/zulu-21.jdk" "${home}/Library/Java/JavaVirtualMachines/"
    '';
  };

  home.stateVersion = "25.11";

  # Remove `Last login:` prompt
  home.file.".hushlogin" = {
    text = "";
  };

  targets.darwin.defaults = {
    # DS_Store
    "com.apple.desktopservices" = {
      DSDontWriteUSBStores = true;
      DSDontWriteNetworkStores = true;
    };
  };
}
