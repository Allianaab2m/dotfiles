{
  programs.git = {
    signing = {
      format = "openpgp";
      key = "FB67765B0A037161988AA5ABC92D5A98C96A21F7!";
      signByDefault = true;
    };
    includes = [
      {
        condition = "gitdir:~/ghq/github.com/emobi-co-jp/";
        path = "~/ghq/github.com/emobi-co-jp/.gitconfig";
      }
    ];
  };
}
