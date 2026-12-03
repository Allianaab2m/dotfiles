# Yubikey の FIDO2 鍵を使う
{
  programs.ssh.settings."*" = {
    IdentityFile = [
      "~/.ssh/id_ed25519_sk_5c"
      "~/.ssh/id_ed25519_sk_nano"
      "~/.ssh/id_ed25519"
    ];
    IdentitiesOnly = true;
  };
}
