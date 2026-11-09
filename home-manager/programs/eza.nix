{ pkgs, ... }:
let
  emela = {
    filename.foreground = "#32C8A9";
    icon = {
      # PlemolJP35 Console NF に後から足した emela のロゴ（pkgs/plemoljp-nf-emela）
      glyph = builtins.fromJSON ''"\udbc0\udc00"''; # U+100000
      style.foreground = "#32C8A9";
    };
  };
in
{
  # programs.eza を有効にすると catppuccin の autoEnable で配色まで変わるので，theme.yml だけ置く．
  # macOS の eza は ~/Library/Application Support/eza を読む．EZA_CONFIG_DIR で ~/.config に向けると，
  # 変数を持たない既存のシェル（herdr の pane など）では効かないので，既定の場所に置く
  home.file."Library/Application Support/eza/theme.yml".source =
    (pkgs.formats.yaml { }).generate "eza-theme"
      {
        extensions.emel = emela;
      };
}
