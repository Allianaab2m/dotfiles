{ config, ... }:
{
  imports = [
    ./programs
  ];

  # dotfiles 内のファイルを，store を経由せず書き換えられるリンクとして置く
  _module.args.dotfiles = rec {
    root = "${config.home.homeDirectory}/dotfiles";
    link = path: config.lib.file.mkOutOfStoreSymlink "${root}/${path}";
  };
}
