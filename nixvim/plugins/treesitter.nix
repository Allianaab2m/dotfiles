{ config, pkgs, ... }:
let
  # nvim-treesitter に無い grammar
  grammars = import ../pkgs/grammars.nix { inherit pkgs; };
in
{
  plugins.treesitter = {
    enable = true;
    grammarPackages = config.plugins.treesitter.package.allGrammars ++ builtins.attrValues grammars;
    # ハイライトは filetype ごとに ftplugin/ で始めるので，ここでは有効にしない
  };
}
