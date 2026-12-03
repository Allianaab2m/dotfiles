# Marisa - Apple M3 MacBook Air 13"
{ pkgs, ... }:
{
  imports = [
    ./cask.nix
    ./git.nix
    ./omniwm.nix
    ./ssh.nix
    ./zsh.nix
  ];

  home.packages = with pkgs; [
    jdk21
    ibm-plex
    google-cloud-sdk
    tex-fmt
    pulumi
    pulumi-esc
    pulumiPackages.pulumi-nodejs
    stripe-cli
  ];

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
