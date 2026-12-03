# 鍵の選び方（IdentityFile / IdentityAgent）は端末ごとに違うので hosts/<host>/ssh.nix に置く
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;   # 古い既定値を入れない
  };
}
