{ inputs, ... }:
{
  imports = [
    ./programs
  ];

  nixpkgs = {
    overlays = [
      (_f: p: {
        yt-dlp = p.yt-dlp.overridePythonAttrs (o: {
          # don't use gnome keyring
          dependencies = (
            __filter (
              p:
              !(__elem p.pname [
                "cffi"
                "secretstorage"
              ])
            ) o.dependencies
          );
        });
      })
      inputs.brew-nix.overlays.default
      inputs.llm-agents.overlays.shared-nixpkgs
    ];
    config = {
      allowUnfree = true;
    };
  };

  programs.home-manager.enable = true;
}
