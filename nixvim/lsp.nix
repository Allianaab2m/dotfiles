{ lib, pkgs, ... }:
let
  glyph = hex: "${builtins.fromJSON ''"\u${hex}"''} ";
  picker = key: name: desc: {
    mode = "n";
    inherit key;
    action.__raw = "function() Snacks.picker.${name}() end";
    options = {
      silent = true;
      inherit desc;
    };
  };
  buf = key: lspBufAction: desc: {
    mode = "n";
    inherit key lspBufAction;
    options = {
      silent = true;
      inherit desc;
    };
  };

  # プロジェクトや mise で入れるもの．Nix の版は渡さず，PATH にあるものを使う
  fromProject = [
    "biome"
    "buf_ls" # proto と buf.yaml など
    "emela"
    "fallow"
    "gleam"
    "moonbit_lsp"
    "oxlint"
    "ruby_lsp"
    "rust_analyzer"
  ];

  # Nix で入れるもの．PATH の末尾に足すので，プロジェクトの版があればそちらが勝つ
  fromNix = {
    lua_ls = pkgs.lua-language-server;
    vtsls = pkgs.vtsls;
    gopls = pkgs.gopls;
    jsonls = pkgs.vscode-json-languageserver;
    postgres_lsp = pkgs.postgres-language-server; # 接続先はプロジェクト直下の postgres-language-server.jsonc
  };
in
{
  # 各サーバーの既定値．こちらで変える分は lsp-settings.nix と config/nvim/after/lsp（shared-lua.nix）
  plugins.lspconfig.enable = true;

  extraPlugins = [
    {
      plugin = pkgs.vimPlugins.tiny-code-action-nvim;
      optional = true;
    }
  ];
  plugins.lz-n.plugins = [
    {
      __unkeyed-1 = "tiny-code-action.nvim";
      event = "LspAttach";
      after.__raw = ''
        function()
          require("tiny-code-action").setup({
            backend = "delta",
            backend_opts = { delta = { header_lines_to_remove = 4, args = {} } },
          })
        end
      '';
    }
  ];

  lsp = {
    # intellij (Kotlin), flix, lean はプラグインが自分で起動する（plugins/languages.nix）
    servers = lib.mkMerge [
      { "*".config.root_markers = [ ".git" ]; }
      (lib.genAttrs fromProject (_: {
        enable = true;
        package = null;
      }))
      (lib.mapAttrs (_: package: {
        enable = true;
        inherit package;
        packageFallback = true;
      }) fromNix)
      (import ./lsp-settings.nix)
    ];

    keymaps = [
      (buf "K" "hover" "hover doc")
      (buf "cr" "rename" "lsp rename")
      {
        mode = "n";
        key = "ca";
        action.__raw = ''function() require("tiny-code-action").code_action() end'';
        options = {
          silent = true;
          desc = "lsp code action";
        };
      }
      (picker "gd" "lsp_definitions" "lsp definitions")
      (picker "gD" "lsp_declarations" "lsp declarations")
      (picker "gr" "lsp_references" "lsp references")
      (picker "gI" "lsp_implementations" "lsp implementations")
      (picker "gt" "lsp_type_definitions" "lsp type definitions")
      # godoc.nvim (<leader>fd) は標準ライブラリしか逆引きできないので，自分のコードはこちらで引く
      (picker "<leader>fs" "lsp_workspace_symbols" "lsp workspace symbols")
    ];

    onAttach = ''
      if client:supports_method("textDocument/documentSymbol") then
        require("nvim-navic").attach(client, bufnr)
      end

      if client.name == "biome" then
        vim.api.nvim_create_autocmd("BufWritePre", {
          group = vim.api.nvim_create_augroup("BiomeFixAll", { clear = true }),
          callback = function()
            vim.lsp.buf.code_action({
              context = { only = { "source.fixAll.biome" }, diagnostics = {} },
              apply = true,
            })
          end,
        })
      end
    '';
  };

  # gr を押したときに待たされないよう，gr で始まる既定のマップを消す
  extraConfigLua = ''
    for _, key in ipairs({ "gra", "gri", "grn", "grr", "grt" }) do
      pcall(vim.keymap.del, "n", key)
    end
  '';

  userCommands.LspDiagnosticReset.command.__raw = "function() vim.diagnostic.reset() end";

  diagnostic.settings = {
    # LSP が付くと tiny-inline-diagnostic が代わりに出し，こちらは切れる
    virtual_text = true;
    underline = true;
    update_in_insert = false;
    severity_sort = true;
    signs.text.__raw = ''
      {
        [vim.diagnostic.severity.ERROR] = "${glyph "f057"}",
        [vim.diagnostic.severity.WARN] = "${glyph "f06a"}",
        [vim.diagnostic.severity.INFO] = "${glyph "f05a"}",
        [vim.diagnostic.severity.HINT] = "${glyph "ea61"}",
      }
    '';
  };
}
