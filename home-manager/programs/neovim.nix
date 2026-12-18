{
  pkgs,
  lib,
  dotfiles,
  ...
}:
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
      postgres-language-server
      nil
      stylua
      nixfmt
    ];
  };

  # Route "open this file" into the Neovim that owns the current herdr
  # workspace instead of nesting a new one. With no server reachable the shim
  # execs a plain nvim, so it stays a valid $EDITOR outside herdr too.
  home.sessionVariables = {
    EDITOR = "${dotfiles.root}/config/bin/nvim-open";
    VISUAL = "${dotfiles.root}/config/bin/nvim-open";
  };

  home.file.".local/bin/nvim-open".source = dotfiles.link "config/bin/nvim-open";
  home.file.".local/bin/herdr-nvim-tab".source = dotfiles.link "config/bin/herdr-nvim-tab";
  # Agent review comments drawn as ghost text (config/nvim/lua/config/review.lua)
  home.file.".local/bin/nvim-review".source = dotfiles.link "config/bin/nvim-review";

  # programs.neovim が init.lua を生成しないようにして，設定ディレクトリごと dotfiles を指す
  xdg.configFile."nvim/init.lua".enable = lib.mkForce false;
  xdg.configFile."nvim".source = dotfiles.link "config/nvim";
}
