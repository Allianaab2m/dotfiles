{ lib, ... }:
let
  # ホストを問わず入れるもの．ホスト固有の cask は nix-darwin/hosts/<host> に置く
  tools = [
    "azookey"
    "1password"
    # brew-nix だと版を固定するしかなく，本体の自動更新を switch のたびに古い版で上書きしてしまう．
    # cask は auto_updates なので，greedy にしない限り brew upgrade は触らず本体の更新に任せられる
    "raycast"
    # メニューバーの整理（Ice の後継）．auto_updates なので raycast と同じ理由で brew-nix ではなくここに置く．
    # 2.x が macOS 15〜26 用．macOS 27 前に cask が 3.x へ移ったら thaw-app/tap/thaw@2 に固定する
    "thaw"
  ];
  keybind = [
    "karabiner-elements"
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
    casks = tools ++ keybind;
  };
}
