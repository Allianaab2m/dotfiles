{ dotfiles, ... }:
{
  # Karabiner-Elements は karabiner.json を置き換えて保存するので，ファイル単位のリンクは切れる．
  # 公式の案内どおりディレクトリごと dotfiles を指す（本体は brew.nix の cask）
  xdg.configFile."karabiner".source = dotfiles.link "config/karabiner";
}
