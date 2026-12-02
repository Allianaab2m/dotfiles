{ dotfiles, ... }:
{
  # `mise use -g` が書き換えるので store ではなく dotfiles を直接指す
  xdg.configFile."mise/config.toml".source = dotfiles.link "config/mise/config.toml";
}
