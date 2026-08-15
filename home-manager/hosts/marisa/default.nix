# Marisa - Apple M3 MacBook Air 13"
{ pkgs, dotfiles, ... }:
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

  xdg.configFile."atcoder-cli-nodejs".source = dotfiles.link "config/atcoder-cli-nodejs";

  # /usr/libexec/java_home から見えるようにする
  home.file."Library/Java/JavaVirtualMachines/zulu-21.jdk".source =
    "${pkgs.jdk21}/Library/Java/JavaVirtualMachines/zulu-21.jdk";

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
