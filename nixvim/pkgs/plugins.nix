# nixpkgs に無いか，版が合わない Vim プラグイン．
# 版は config/nvim/lazy-lock.json と同じ commit に揃えてあり，移行の前後で動きを比べられる
{ pkgs, lib }:
let
  plugin =
    {
      pname,
      repo,
      rev,
      hash,
      ...
    }@args:
    pkgs.vimUtils.buildVimPlugin (
      {
        inherit pname;
        version = "0-unstable-${builtins.substring 0 7 rev}";
        src = pkgs.fetchFromGitHub {
          owner = lib.head (lib.splitString "/" repo);
          repo = lib.last (lib.splitString "/" repo);
          inherit rev hash;
        };
        # require の確認は依存プラグイン込みでしか通らないので，nixvim 全体の起動で確かめる
        doCheck = false;
        meta.homepage = "https://github.com/${repo}";
      }
      // removeAttrs args [
        "pname"
        "repo"
        "rev"
        "hash"
      ]
    );
in
{
  budoux-lua = plugin {
    pname = "budoux.lua";
    repo = "delphinus/budoux.lua";
    rev = "7f23658b127b9a74aae5b388fefcd997be30cbfc";
    hash = "sha256-obBkZym7E4lMhFFIaGt8yWArFcVqi+jqUkSVFbbynpw=";
  };
  flix-nvim = plugin {
    pname = "flix";
    repo = "flix/nvim";
    rev = "7e653682a3865aebfa9e45dd725201ae749cf61a";
    hash = "sha256-3ieZR0n2cxFcFnw9w4ddPwLetENgDqRyQoP/7ez/Tb8=";
  };
  ghlite-nvim = plugin {
    pname = "ghlite.nvim";
    repo = "daliusd/ghlite.nvim";
    rev = "83fc13c8bf1626e8f052da3e7f15e4c9c491b412";
    hash = "sha256-2F+c2ezCLiDNTOXMPmZAPWxQd6pMzk9b2pzUKhhuLYE=";
  };
  godoc-nvim = plugin {
    pname = "godoc.nvim";
    repo = "fredrikaverpil/godoc.nvim";
    rev = "54a7c3b14f6391a299b94db7c18d3a9ee1e31bde";
    hash = "sha256-PRAiWf8DprhIHnRJpZp4ctKOhZ/FDjNcF2GNtE4bE4s=";
  };
  herdr-agents-nvim = plugin {
    pname = "herdr-agents.nvim";
    repo = "ctbaum/herdr-agents.nvim";
    rev = "a34fae97b2e145711195a35bf60514d22b1a6d45";
    hash = "sha256-kPERsygw8oYpB07WEtLW187S6DTd2Em5aBNjszgTA9o=";
  };
  intellij-lsp-nvim = plugin {
    pname = "intellij-lsp.nvim";
    repo = "JetBrains/intellij-lsp.nvim";
    rev = "77dc3e118a381e59f0d0b3e368e4b3a088280ab7";
    hash = "sha256-lBSiLBvavTf1qzxOE7VPC0JdhWZgGQHxKc3mrANAiuE=";
  };
  # nixpkgs の版は古い query を持っていて，pkgs/grammars.nix の lean の grammar と合わない
  lean-nvim = plugin {
    pname = "lean.nvim";
    repo = "Julian/lean.nvim";
    rev = "6c0eef7a64a5ddff4889a8be19e4f6079c8cb55f";
    hash = "sha256-HfRLLcLdzg4A8yoqGSiEZW0tvzKVg57AnTtrRJGRQBA=";
  };
  # プレビューの本体は typescript/ にある Bun のアプリ．store は書き込めないので，ここでビルドしておく
  mark-nvim =
    let
      args = rec {
        pname = "mark.nvim";
        repo = "roerohan/mark.nvim";
        rev = "25bc2bd72a9fbcc38d643dbc089ca7d5996e72bb";
        hash = "sha256-n0eGiHt70npYxQq7hvlx1LXOYLm2M1hTbgcAp2PnWhw=";
      };
      nodeModules = pkgs.stdenvNoCC.mkDerivation {
        name = "mark.nvim-node-modules";
        src = pkgs.fetchFromGitHub {
          owner = "roerohan";
          repo = "mark.nvim";
          inherit (args) rev hash;
        };
        nativeBuildInputs = [ pkgs.bun ];
        dontConfigure = true;
        dontFixup = true;
        buildPhase = ''
          cd typescript
          export HOME=$TMPDIR
          bun install --frozen-lockfile --production --ignore-scripts --no-progress --backend=copyfile
        '';
        installPhase = "cp -r node_modules $out";
        outputHashMode = "recursive";
        # @opentui/core のネイティブ部分が OS ごとに違うので，aarch64-darwin 専用
        outputHash = "sha256-wFo0KEwVGwuK0V1dkWm3zBPc2WoT8N94uvpM551MIgQ=";
      };
    in
    plugin (
      args
      // {
        nativeBuildInputs = [ pkgs.bun ];
        postPatch = ''
          ln -s ${nodeModules} typescript/node_modules
          (cd typescript && HOME=$TMPDIR bun build src/main.ts --target=bun --outdir=dist --packages=external)
        '';
      }
    );
  md-render-nvim = plugin {
    pname = "md-render.nvim";
    repo = "delphinus/md-render.nvim";
    rev = "eacb9d9c5d97eba1eab9d5806d89aa1cc9952c16";
    hash = "sha256-qo3pLxfd0TLQKnM+IbIQtF6W5L7Lrr8Yn0CxBBiqNC8=";
  };
  nvim-eslint = plugin {
    pname = "nvim-eslint";
    repo = "esmuellert/nvim-eslint";
    rev = "3c893af4152a417742e6ce96d9468b3f26359006";
    hash = "sha256-e6uUyMKlY8o+xqcvISpT+TRX6MqOtCK4ShMs4qY1XFY=";
  };
  package-license-viewer = plugin rec {
    pname = "package-license-viewer";
    repo = "otnc/package-license-viewer";
    rev = "454dbdf5be33218cea5b13344cf18f4e7149aab1";
    hash = "sha256-ND5tiN0nxPfLdh96Peyqn3L5xbpKNG73q7UzCgUldtc=";
    passthru.server = pkgs.buildNpmPackage {
      pname = "package-license-viewer-server";
      version = "0-unstable-${builtins.substring 0 7 rev}";
      src = pkgs.fetchFromGitHub {
        owner = "otnc";
        repo = "package-license-viewer";
        inherit rev hash;
      };
      npmDepsHash = "sha256-Ep+HtaDkRLclA5IZ33M6SRvJW4Rc/PGRRBuv0NG26M4=";
      npmFlags = [ "--ignore-scripts" ];
      npmBuildScript = "compile:lsp";
      installPhase = ''
        mkdir -p $out
        cp -r packages/lsp-server/dist/. $out/
      '';
    };
  };
  ts-error-translator-nvim = plugin {
    pname = "ts-error-translator.nvim";
    repo = "dmmulroy/ts-error-translator.nvim";
    rev = "558abff11b9e8f4cefc0de09df780c56841c7a4b";
    hash = "sha256-kjZwfvb0B7GC4dBBSdgC/zRmCUCfCm4H5J+8SFzANJ4=";
  };
}
