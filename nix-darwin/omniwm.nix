{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.omniwm ];

  # Do not manage this with Home Manager: it has a separate existing profile.
  launchd.user.agents.omniwm = {
    command = "${pkgs.omniwm}/Applications/OmniWM.app/Contents/MacOS/OmniWM";
    serviceConfig = {
      KeepAlive = true;
      RunAtLoad = true;
    };
    managedBy = "nix-darwin OmniWM configuration";
  };
}
