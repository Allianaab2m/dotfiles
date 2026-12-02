{ dotfiles, ... }:
{
  # OmniWM は設定画面から settings.toml を書き換えるので，store ではなく dotfiles を直接指す．
  # ファイルを置き換えて保存してもリンクが切れないよう，ディレクトリごとリンクする
  xdg.configFile."omniwm".source = dotfiles.link "config/omniwm";
}
