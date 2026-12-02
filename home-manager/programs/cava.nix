{ ... }:
{
  # catppuccin の autoEnable が color を上書きするので cava だけ外す
  catppuccin.cava.enable = false;

  programs.cava = {
    enable = true;
    settings = {
      input = {
        # nixpkgs の cava は既定が pulseaudio で，macOS では起動できない
        method = "portaudio";
        # macOS はスピーカーの音を直接取れないので，BlackHole（brew.nix の cask）経由で受ける．
        # Audio MIDI 設定で「スピーカー + BlackHole 2ch」の複数出力装置を作り，出力をそれにしておく
        source = "BlackHole 2ch";
      };
      # beryl のエメラルド（下から deep → light → mint）
      color = {
        gradient = 1;
        gradient_color_1 = "'#0F6353'";
        gradient_color_2 = "'#24C0A1'";
        gradient_color_3 = "'#A9E3D6'";
      };
    };
  };
}
