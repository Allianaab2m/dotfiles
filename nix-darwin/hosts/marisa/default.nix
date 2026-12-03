# Marisa - Apple M3 MacBook Air 13"
{ ... }:
let
  tools = [
    "tailscale-app"
    "orbstack"
    "parsec"
    "wireshark-app"
    # cava にスピーカーの音を渡す仮想オーディオデバイス
    "blackhole-2ch"
  ];
  msoffice = [
    "microsoft-word"
    "microsoft-excel"
    "microsoft-powerpoint"
    "windows-app"
  ];
in
{
  homebrew = {
    # Raycast の Now Playing 拡張が macOS の Now Playing を読むのに使う．nixpkgs に無い
    brews = [ "media-control" ];
    casks = tools ++ msoffice;
  };
}
