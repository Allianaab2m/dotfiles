{ pkgs, ... }:
let
  browser = with pkgs.brewCasks; [
    arc
    zen
    (google-chrome.overrideAttrs (oldAttrs: {
      src = pkgs.fetchurl {
        url = builtins.head oldAttrs.src.urls;
        hash = "sha256-H92sFAm/BJXSFdcACfVoxoVaqMgF8t2hdI9Aujk6Sg4=";
      };
    }))
  ];
  note = with pkgs.brewCasks; [
    notion
    obsidian
  ];
  dev = with pkgs.brewCasks; [
    gitify
    cmux
    coderabbit
  ];
  communication = with pkgs.brewCasks; [
    discord
    slack
  ];
  keybind = with pkgs.brewCasks; [
    homerow
  ];
  misc = with pkgs.brewCasks; [
    gimp
    inkscape
    raspberry-pi-imager
    obs
    # cask の更新が Raycast 本体の自動更新より遅く，switch のたびに古い版で上書きされる
    (raycast.overrideAttrs (oldAttrs: rec {
      version = "2.10.1.0";
      src = pkgs.fetchurl {
        url = "https://x.raycast-releases.com/download?platform=macos&architecture=arm64&version=${version}";
        hash = "sha256-tjTPKzF/FmcreBZzSV3XkLKVMAlRKd9Qkbumw8e9u/0=";
      };
    }))
    jordanbaird-ice
    battery
    keycastr
  ];
in
{
  home.packages =
    browser
    ++ note
    ++ dev
    ++ keybind
    ++ communication
    ++ misc
    ++ [
      pkgs.brewCasks."visual-studio-code@insiders"
    ];
}
