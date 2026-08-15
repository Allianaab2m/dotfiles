{ pkgs, config, lib, ... }:
{
  programs.neovim = {
    enable = true;
    # $EDITOR is the nvim-open shim below, not a bare nvim.
    defaultEditor = false;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;
    extraPackages = with pkgs; [
      lua-language-server
      typescript-language-server
      gopls
      nil
      pyright
      stylua
      nixfmt
    ];
  };

  # Route "open this file" into the Neovim that owns the current herdr
  # workspace instead of nesting a new one. With no server reachable the shim
  # execs a plain nvim, so it stays a valid $EDITOR outside herdr too.
  home.sessionVariables = {
    EDITOR = "${config.home.homeDirectory}/dotfiles/config/bin/nvim-open";
    VISUAL = "${config.home.homeDirectory}/dotfiles/config/bin/nvim-open";
  };

  home.file.".local/bin/nvim-open".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/bin/nvim-open";

  home.file.".local/bin/herdr-nvim-tab".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/bin/herdr-nvim-tab";

  xdg.configFile."nvim/init.lua".enable = lib.mkForce false;

  home.activation.linkNvimConfig = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    ln -snf "${config.home.homeDirectory}/dotfiles/config/nvim" "${config.home.homeDirectory}/.config/nvim"
  '';
}
