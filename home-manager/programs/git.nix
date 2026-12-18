{ dotfiles, ... }:
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Alliana";
        email = "56180684+Allianaab2m@users.noreply.github.com";
      };
      aliases = {
        ad = "add -A";
        st = "status";
        sw = "switch";
        swc = "switch -c";
        cm = "commit -m";
        al = "config --get-regexp ^alias\\.";
        remote-head = "symbolic-ref refs/remotes/origin/HEAD";
        default-branch = "!git remote-head | sed 's!.*/!!'";
        refresh = "fetch --all --prune";
        dead = "!git refresh --quiet && git switch -d $(git remote-head)";
        single = "!git branch | grep -v HEAD | xargs --no-run-if-empty git branch -d";
      };
      init = {
        defaultBranch = "main";
      };
      url = {
        "git@github.com:" = {
          pushInsteadOf = "https://github.com/";
        };
      };
      push = {
        autoSetupRemote = true;
      };
      ghq = {
        user = "Allianaab2m";
      };
      # OmniWM の settings.luau から，マシンごとの絶対パスを含む承認を除いてコミットする（config/omniwm/.gitattributes）
      filter.omniwm-settings.clean = "${dotfiles.root}/config/bin/omniwm-settings-clean";
    };
    # 鍵と署名プログラムはホストごとに違うので home-manager/hosts/<host>/git.nix で入れる
    signing.signByDefault = true;
    ignores = [
      ".DS_Store"
    ];
    # extraConfig = {
    # };
  };
}
