{ dotfiles, ... }:
{
  # nvim と同じく out-of-store symlink にして、rc の編集に
  # home-manager の再ビルドを要らなくする。
  # IdeaVim は XDG パスも見るが、IDE の "Create ~/.ideavimrc" 導線と
  # 揃えるため従来の ~/.ideavimrc に置く。
  home.file.".ideavimrc".source = dotfiles.link "config/ideavim/ideavimrc";
}
