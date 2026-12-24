{
  imports = [
    ./completion.nix
    ./editor.nix
    ./formatting.nix
    ./git.nix
    ./herdr.nix
    ./languages.nix
    ./test.nix
    ./tools.nix
    ./treesitter.nix
    ./ui.nix
  ];

  # 遅延ロードは lz.n に任せる．lazy.nvim の VeryLazy は DeferredUIEnter にあたる
  plugins.lz-n.enable = true;
}
