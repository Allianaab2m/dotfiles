{ inputs, pkgs, ... }:
{
  imports = [
    ./brew.nix
    ./input-sources.nix
    ./nh.nix
    ./omniwm.nix
    ./system.nix
  ];

  nixpkgs = {
    hostPlatform = "aarch64-darwin";
    overlays = import ../overlays.nix inputs;
    config.allowUnfree = true;
  };

  nix = {
    optimise.automatic = true;

    settings = {
      experimental-features = "nix-command flakes";
      max-jobs = 8;

      # cache.nixos.org から NAR を落とす途中でストールすると，既定値 300 秒ぶん
      # まるごと待たされて direnv / nix develop が固まったように見える．
      # 短くしておけば offset から再開されるのですぐ復帰する．
      stalled-download-timeout = 20;
      connect-timeout = 5;

      extra-substituters = [
        "https://cache.numtide.com"
        "https://nix-community.cachix.org"
        "https://ab2m.cachix.org"
      ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "ab2m.cachix.org-1:gQOvR3a+Ttk401dA5hf/i8LvwanRFrtt7TUc7u2/lto="
      ];
      trusted-users = [
        "root"
        "@wheel"
        "@admin"
      ];
    };
  };

  security = {
    pam = {
      services = {
        sudo_local.touchIdAuth = true;
        # herdr などのマルチプレクサの中からでも Touch ID を出せるようにする
        sudo_local.reattach = true;
        sudo_local.watchIdAuth = true;
      };
    };
  };

  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
  ];

  fonts = {
    packages = with pkgs; [
      nerd-fonts.lilex
      plemoljp-nf-emela
      udev-gothic-nf
    ];
  };
}
