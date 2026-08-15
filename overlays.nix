# nix-darwin と home-manager が共有する overlay．
# home-manager は useGlobalPkgs で nix-darwin の pkgs をそのまま使う．
inputs: [
  inputs.brew-nix.overlays.default
  inputs.llm-agents.overlays.shared-nixpkgs
]
