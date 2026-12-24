# nvim-treesitter に無い tree-sitter の grammar
{ pkgs }:
let
  grammar =
    {
      language,
      owner,
      repo ? "tree-sitter-${language}",
      rev,
      hash,
      ...
    }@args:
    pkgs.tree-sitter.buildGrammar (
      {
        inherit language;
        version = "0-unstable-${builtins.substring 0 7 rev}";
        src = pkgs.fetchFromGitHub {
          inherit
            owner
            repo
            rev
            hash
            ;
        };
      }
      // removeAttrs args [
        "owner"
        "repo"
        "rev"
        "hash"
      ]
    );
in
{
  moonbit = grammar {
    language = "moonbit";
    owner = "moonbitlang";
    rev = "6cf40c415f7627c118c5f3735175d00aa2fb59aa";
    hash = "sha256-e/+1qwYBJqms23Vt8VDQKRT3iHbaCueMqMa+LpTQ2uo=";
  };
  # lean.nvim の作者の実験的な grammar
  lean = grammar {
    language = "lean";
    owner = "Julian";
    rev = "c7642ea8d749a4b03c836afeb339601426c9ab0b";
    hash = "sha256-t/JfHojWcLUqnsAyVqQ/vZdML4naB7OVRk/1RU9GZ08=";
  };
  # godoc.nvim の表示用．Go のコード部分は injections で go パーサーに渡る
  godoc = grammar {
    language = "godoc";
    owner = "fredrikaverpil";
    rev = "d12a20fe9f9b4e9c604937d3e66193c33587b4fd";
    hash = "sha256-igq3JD0Jxuw8uRGoTxvXZ275MR6cuKf7qh+dfBcu3Vg=";
  };
  emela = grammar {
    language = "emela";
    owner = "emela-lang";
    repo = "emela";
    location = "editors/tree-sitter-emela";
    rev = "364bfef473c895278323bcdfe6cd37496fec1786";
    hash = "sha256-oFbFxY0CcE8g1cnkKhFd4pT5WtyjZoEF0N50rDEh8YM=";
  };
}
