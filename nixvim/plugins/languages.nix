{
  pkgs,
  lib,
  extraVimPlugins,
  ...
}:
{
  extraPlugins = [
    # lean.nvim が Lean の LSP（lake serve）の起動と infoview を受け持つ．ftplugin で自分から遅延する
    extraVimPlugins.lean-nvim
    pkgs.vimPlugins.plenary-nvim
    extraVimPlugins.budoux-lua
    extraVimPlugins.flix-nvim
    extraVimPlugins.intellij-lsp-nvim
    extraVimPlugins.md-render-nvim
    extraVimPlugins.package-license-viewer
    {
      plugin = extraVimPlugins.nvim-eslint;
      optional = true;
    }
    {
      plugin = extraVimPlugins.ts-error-translator-nvim;
      optional = true;
    }
    {
      plugin = extraVimPlugins.mark-nvim;
      optional = true;
    }
  ];

  # mark.nvim のプレビューが使う
  extraPackagesAfter = [ pkgs.bun ];

  globals = {
    lean_config.mappings = true;

    # 既定は 80 桁で頭打ちになり，広い窓だと左に寄る．窓幅いっぱいまで使う
    md_render_max_width = 9999;

    # 言語サーバーは Nix でビルドしておく．プラグイン任せだと store に書き込もうとして失敗する
    package_license_viewer_server_path = "${extraVimPlugins.package-license-viewer.server}/lspServer.js";
  };

  plugins.lz-n.plugins = [
    {
      __unkeyed-1 = "nvim-eslint";
      ft = [
        "javascript"
        "javascriptreact"
        "typescript"
        "typescriptreact"
      ];
      after.__raw = ''function() require("nvim-eslint").setup({}) end'';
    }
    {
      __unkeyed-1 = "ts-error-translator.nvim";
      event = "DeferredUIEnter";
      after.__raw = ''function() require("ts-error-translator").setup() end'';
    }
    {
      __unkeyed-1 = "mark.nvim";
      ft = "markdown";
      after.__raw = ''function() require("mark").setup() end'';
    }
  ];

  keymaps =
    lib.mapAttrsToList
      (key: v: {
        mode = "n";
        inherit key;
        action = builtins.elemAt v 0;
        options.desc = builtins.elemAt v 1;
      })
      {
        "<leader>mp" = [
          "<Plug>(md-render-preview)"
          "Markdown preview (toggle)"
        ];
        "<leader>mt" = [
          "<Plug>(md-render-preview-tab)"
          "Markdown preview in tab (toggle)"
        ];
        "<leader>ms" = [
          "<cmd>vert MdRender split<CR>"
          "Markdown preview (vsplit)"
        ];
        "<leader>md" = [
          "<Plug>(md-render-demo)"
          "Markdown render demo"
        ];
      };

  extraConfigLua = ''
    require("flix").setup({ jar = "${pkgs.flix}/share/java/flix/flix.jar" })
    vim.lsp.enable("flix")

    -- Kotlin の LSP（サーバーはプラグインが版と sha256 を固定してダウンロードする）．
    -- ft で遅延ロードすると，ソースを開く前に始まるはずのビルドファイルの import が走らない．
    -- 30 日の試用後は IntelliJ IDEA Ultimate のライセンスが要る（:IntellijLspLicense）
    -- サーバーを curl で取りに行くので，無い環境（nix のビルド内の起動チェックなど）では何もしない
    if vim.fn.executable("curl") == 1 then
      require("intellij-lsp").setup(require("dotfiles.overlay").extend("intellij-lsp", {
        -- Java も扱えるが，いまは Kotlin だけを任せる
        filetypes = { "kotlin" },

        -- 補完は blink.cmp の lsp source に出す．組み込み補完が 'completeopt' や <CR> を
        -- 奪わないように，関係する既定を全部切る
        autotrigger = false,
        word_triggers = false,
        completeopt = false,
        enter_accepts_completion = false,

        colorscheme = false,

        -- <leader>ci (herdr-agents) と衝突する．必要なものは ftplugin/kotlin.lua で <leader>k 配下に置く
        keymaps = false,
        -- nvim-dap を入れていない．有効のままだと <leader>b (Snacks) などを Kotlin バッファで上書きする
        run = false,
        debug = false,
      }))
    end
  '';
}
