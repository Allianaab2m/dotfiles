# config/nvim の Lua のうち，処理が主体のものはそのまま共有する．
# Nix に書き写しても得が無く，移行中に 2 か所を直すことになるため
{ lib, ... }:
let
  nvim = ../config/nvim;

  # 要らないもの:
  #   options, keymaps, autocmd, filetype, global, pack … Nix に移した
  #   keymap_admin … 設定の Lua を走査して書き換える画面なので，Nix で書いた設定では働かない
  modules = [
    "abbrev"
    "agent_follow"
    "commands"
    "comment"
    "herdr"
    "lsp_doctor"
    "markdown_list"
    "neotest_lens"
    "neotest_output"
    "review"
    "review_store"
    "treesitter"
    "winbar"
  ];

  # dir 以下のファイルを，runtimepath の同じ位置に置く
  tree =
    dir:
    lib.listToAttrs (
      map (
        file:
        lib.nameValuePair "${dir}/${lib.removePrefix "${toString nvim}/${dir}/" (toString file)}" {
          source = file;
        }
      ) (lib.filesystem.listFilesRecursive (nvim + "/${dir}"))
    );

  # 値だけの LSP 設定は lsp.nix に移した
  movedToNix = map (name: "after/lsp/${name}.lua") [
    "fallow"
    "gopls"
    "jsonls"
    "rust_analyzer"
    "vtsls"
  ];
in
{
  extraFiles =
    lib.listToAttrs (
      map (
        name: lib.nameValuePair "lua/config/${name}.lua" { source = nvim + "/lua/config/${name}.lua"; }
      ) modules
    )
    // tree "ftplugin"
    // removeAttrs (tree "after") movedToNix
    // lib.mapAttrs' (
      name: _: lib.nameValuePair "lua/dotfiles/${name}" { source = ./lua/dotfiles + "/${name}"; }
    ) (builtins.readDir ./lua/dotfiles);

  # treesitter の predicate は，ftplugin がハイライトを始める前に登録しておく
  extraConfigLuaPre = ''
    require("config.treesitter")
  '';

  extraConfigLua = ''
    require("config.abbrev")
    require("config.commands")
    require("config.herdr")
    require("config.review")
    require("config.agent_follow")
    require("config.comment")
    require("config.lsp_doctor")
    require("dotfiles.keymaps")
    require("dotfiles.winbar")
  '';
}
