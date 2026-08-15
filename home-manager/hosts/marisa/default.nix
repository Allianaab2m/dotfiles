# Marisa - Apple M3 MacBook Air 13"
{ pkgs, ... }:
rec {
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
      export ROOT="${home.homeDirectory}/dotfiles"
      ln -snf "$ROOT/config/atcoder-cli-nodejs" "${home.homeDirectory}/.config/"
      ln -sf "${pkgs.jdk21}/Library/Java/JavaVirtualMachines/zulu-21.jdk" "${home.homeDirectory}/Library/Java/JavaVirtualMachines/"
    '';
  };

  home = {
    username = "alliana";
    homeDirectory = "/Users/${home.username}";
    stateVersion = "25.11";
  };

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
