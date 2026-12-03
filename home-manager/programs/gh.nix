{ pkgs, ... }:
{
  programs.gh = {
    enable = true;
    extensions = [
      pkgs.gh-f
      pkgs.gh-stack
    ];
    # $EDITOR の nvim-open は Neovim が --remote-wait 非対応のため閉じるのを待てず、
    # gh pr create 等の本文が書く前に送られてしまう。gh だけ素の nvim で開いて待たせる
    settings.editor = "nvim";
  };
}
