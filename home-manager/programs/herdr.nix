{ dotfiles, ... }:
{
  # herdr と hunk の本体は package.nix．herdr のディレクトリには session や socket も入るので，
  # 設定ファイルだけをリンクする
  xdg.configFile."herdr/config.toml".source = dotfiles.link "config/herdr/config.toml";
  xdg.configFile."hunk/config.toml".source = dotfiles.link "config/hunk/config.toml";
}
