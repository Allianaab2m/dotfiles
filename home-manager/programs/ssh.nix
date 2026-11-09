{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;   # 古い既定値を入れない
    settings."*" = {
      IdentityFile = [
        "~/.ssh/id_ed25519_sk_5c"
        "~/.ssh/id_ed25519_sk_nano"
        "~/.ssh/id_ed25519"
      ];
      IdentitiesOnly = true;
    };
  };
}
