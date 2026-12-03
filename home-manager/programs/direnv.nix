{ config, ... }:
let
  home = config.home.homeDirectory;

  # 個人アカウント（Allianaab2m）の gh トークンを使わせるディレクトリ。
  # それ以外は gh のキーリングでアクティブなアカウントのまま
  personalEnvrcs = [
    "${home}/ghq/github.com/Allianaab2m/.envrc"
    "${home}/dotfiles/.envrc"
  ];
in
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    stdlib = ''
      # gh のキーリングにある指定アカウントのトークンを，このディレクトリでだけ gh に使わせる。
      # GH_TOKEN は GITHUB_TOKEN やキーリングのアクティブなアカウントより優先される
      use_gh_account() {
        local token
        if token="$(gh auth token --hostname github.com --user "$1" 2>/dev/null)" && [ -n "$token" ]; then
          export GH_TOKEN="$token"
        else
          log_error "gh: $1 is not logged in (run: gh auth login)"
        fi
      }
    '';

    # 中身はトークンを読むだけなので，direnv allow を省く
    config.whitelist.exact = personalEnvrcs;
  };

  # ~/ghq/github.com/Allianaab2m 配下の個人リポジトリをまとめて対象にする（~/dotfiles の分はリポジトリにある）
  home.file."ghq/github.com/Allianaab2m/.envrc".text = ''
    use gh_account Allianaab2m
  '';
}
