{ lib, ... }:
let
  tools = [
    "tailscale-app"
    "azookey"
    "1password"
    "orbstack"
    "parsec"
    "wireshark-app"
  ];
  keybind = [
    "karabiner-elements"
  ];
  msoffice = [
    "microsoft-word"
    "microsoft-excel"
    "microsoft-powerpoint"
    "windows-app"
  ];
in
{
  # brew のコマンドは Nix の版より後ろに置く
  environment.systemPath = lib.mkAfter [ "/opt/homebrew/bin" ];

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
      upgrade = true;
      # Homebrew 5.x で `brew bundle --cleanup` 単体は禁止され、
      # --force / --force-cleanup / $HOMEBREW_ASK が必須になったため付与する。
      extraFlags = [ "--force-cleanup" ];
    };
    casks = tools ++ keybind ++ msoffice;
  };
}
