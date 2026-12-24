{
  plugins = {
    friendly-snippets.enable = true;
    colorful-menu.enable = true;

    # VSCode と同じ補完の操作感にする．
    #   - 打つとメニューが開き，1 番目の候補に常にフォーカスがある
    #   - <Tab> / <CR> で確定．↑↓ / <C-n> <C-p> で移動（移動しても文字は入らない）
    #   - スニペットの中でも，メニューが出ていれば <Tab> は確定，出ていなければ次の
    #     プレースホルダーへ
    blink-cmp = {
      enable = true;
      lazyLoad.settings.event = "DeferredUIEnter";
      settings = {
        keymap = {
          # <Tab>: 確定 → スニペットの次へ → タブ文字，の順．<S-Tab>: スニペットの前へ
          preset = "super-tab";
          "<Tab>" = [
            "accept"
            "snippet_forward"
            "fallback"
          ];
          "<CR>" = [
            "accept"
            # Markdown の箇条書きを続ける．blink がバッファローカルの <CR> を張り直すので ftplugin ではなくここで呼ぶ
            { __raw = ''function() return require("config.markdown_list").cr() end''; }
            "fallback"
          ];
          # 何もないところから補完を開く．プリセットの <C-space> は macOS の入力ソース切り替えに取られる
          "<C-n>" = [
            "select_next"
            "show"
          ];
        };

        sources.default = [
          "lsp"
          "path"
          "snippets"
          "buffer"
        ];

        completion = {
          ghost_text.enabled = true;
          documentation.auto_show = true;
          list.selection = {
            preselect = true;
            auto_insert = false;
          };
          menu = {
            # プレースホルダーを選んでいるだけ（select モード）のときはメニューを出さない．
            # 打ち始めれば insert モードになり，いつもどおり開く
            auto_show.__raw = ''function() return vim.api.nvim_get_mode().mode ~= "s" end'';
            draw = {
              columns.__raw = ''{ { "kind_icon" }, { "label", gap = 1 } }'';
              components.label = {
                text.__raw = ''function(ctx) return require("colorful-menu").blink_components_text(ctx) end'';
                highlight.__raw = ''function(ctx) return require("colorful-menu").blink_components_highlight(ctx) end'';
              };
            };
          };
        };
      };
    };

    mini-pairs = {
      enable = true;
      # mini.pairs は setup 時点で <CR> / <BS> の imap が既にあると（バッファローカルでも）
      # 自前のグローバルマップを作らない．blink.cmp の fallback はグローバルマップを呼ぶので，必ず張っておく
      luaConfig.post = ''
        vim.keymap.set("i", "<CR>", "v:lua.MiniPairs.cr()", {
          expr = true,
          replace_keycodes = false,
          desc = "MiniPairs <CR>",
        })
        vim.keymap.set("i", "<BS>", "v:lua.MiniPairs.bs()", {
          expr = true,
          replace_keycodes = false,
          desc = "MiniPairs <BS>",
        })
      '';
      lazyLoad.settings.event = "InsertEnter";
    };
  };
}
