let
  glyph = hex: builtins.fromJSON ''"\u${hex}"'';
in
{
  plugins = {
    mini-diff = {
      enable = true;
      settings.view = {
        style = "sign";
        signs = {
          add = "▎";
          change = "▎";
          delete = glyph "f0da";
        };
      };
      lazyLoad.settings.event = "DeferredUIEnter";
    };
    mini-git = {
      enable = true;
      lazyLoad.settings.cmd = "Git";
    };
  };
}
