{ dotfiles, ... }:
{
  # opencode 本体はインストーラで ~/.opencode に入る．~/.config/opencode には plugin の
  # node_modules や状態も置かれるので，設定ファイルだけをリンクする
  xdg.configFile."opencode/opencode.jsonc".source = dotfiles.link "config/opencode/opencode.jsonc";
  xdg.configFile."opencode/cli.json".source = dotfiles.link "config/opencode/cli.json";
}
