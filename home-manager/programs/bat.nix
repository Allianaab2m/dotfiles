{ config, lib, ... }:
let
  # 開発中の beryl.vim の clone の生成物を直接指す．
  # scripts/build.lua で作り直したら `bat cache --build` で取り込む（switch でも走る）
  berylTheme = "${config.home.homeDirectory}/ghq/github.com/Allianaab2m/beryl.vim/extras/bat/beryl.tmTheme";
in
{
  # catppuccin の autoEnable が theme を上書きするので bat だけ外す
  catppuccin.bat.enable = false;

  programs.bat = {
    enable = true;
    config.theme = "beryl";
  };

  xdg.configFile."bat/themes/beryl.tmTheme".source = config.lib.file.mkOutOfStoreSymlink berylTheme;

  # bat と delta はキャッシュに入ったテーマしか読まない
  home.activation.batCacheBeryl = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${lib.getExe config.programs.bat.package} cache --build
  '';
}
