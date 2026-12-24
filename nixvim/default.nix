# Nixvim 版の Neovim．`nix run .#nixvim` で，常用の nvim（config/nvim）に触らずに試せる．
# 移行の状況と，まだ移していないものは nixvim/README.md にまとめてある
{
  imports = [
    ./options.nix
    ./keymaps.nix
    ./autocmds.nix
    ./filetype.nix
    ./shared-lua.nix
    ./lsp.nix
    ./plugins
  ];

  viAlias = true;
  vimAlias = true;
  withRuby = false;
  withPython3 = false;
  luaLoader.enable = true;
}
