{
  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        spinner = {
          frames = [
            ""
            ""
            ""
            ""
            ""
            ""
          ];
          rate = 100;
        };
      };
      git = {
        # lazygit 0.66 で git.pagers[].pager から改名された。旧名のままだと起動時に設定を
        # 書き換えようとし、home-manager の config.yml は読み取り専用なので起動に失敗する
        diffRenderers = [
          { command = "delta --dark --paging=never"; }
        ];
        allBranchesLogCmds = [
          "git log --graph --color=always --date=format:'%Y-%m-%d %H:%M' --pretty=format:'%C(#a0a0a0 reverse)%h%Creset %C(cyan)%ad%Creset %C(#dd4814)%ae%Creset %C(yellow reverse)%d%Creset %n%C(white bold)%s%Creset%n' --"
        ];
        # branchLogCmd = "git log --graph --color=always --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' {{branchName}} --";
        branchLogCmd = "sh -c 'git log --graph --color=always --abbrev-commit --decorate --oneline {{branchName}} -- | sed -e s/\\\\*// -e s/\\\\|/│/'";
      };
    };
  };
}
