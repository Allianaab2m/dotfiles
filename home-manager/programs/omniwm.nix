{ dotfiles, ... }:
{
  # OmniWM は設定画面から settings.luau の値をその場で書き換えるので，store ではなく dotfiles を直接指す．
  # ファイルを置き換えて保存してもリンクが切れないよう，ディレクトリごとリンクする．
  # モニタごとの設定は display UUID の行として持ち，つながっていない display の行は無視されるので，
  # 全ホストで同じ settings.luau を共有する
  xdg.configFile."omniwm".source = dotfiles.link "config/omniwm";
}
