{
  pkgs,
  extraVimPlugins,
  ...
}:
{
  # ktlint などプロジェクトの版に合わせて入れるツールは，今は mason の ~/.local/share/nvim/mason を引き続き使う
  extraPlugins = [
    pkgs.vimPlugins.mason-nvim
    pkgs.vimPlugins.async-nvim
    {
      plugin = extraVimPlugins.ghlite-nvim;
      optional = true;
    }
    {
      plugin = extraVimPlugins.godoc-nvim;
      optional = true;
    }
  ];
  extraConfigLua = ''
    require("mason").setup({})
  '';

  # SQL をバッファから DB に流して結果を見る．補完・診断は postgres_lsp に任せる．
  # 接続先は :DBUIAddConnection で登録する（~/.local/share/db_ui/connections.json に保存され，dotfiles には載らない）
  globals = {
    db_ui_use_nerd_fonts = 1;
    # 保存時にクエリを流さない．実行は <leader>S（dadbod-ui の既定）で明示的に行う
    db_ui_execute_on_save = 0;
  };
  keymaps = [
    {
      mode = "n";
      key = "<leader>D";
      action = "<cmd>DBUIToggle<cr>";
      options.desc = "toggle DB UI";
    }
  ];

  plugins = {
    vim-dadbod.enable = true;
    vim-dadbod-ui.enable = true;

    # Taskfile のタスクを snacks picker で選んで overseer で実行する（lua/dotfiles/pick_task.lua）
    overseer = {
      enable = true;
      lazyLoad.settings = {
        cmd = [
          "OverseerRun"
          "OverseerToggle"
        ];
        keys = [
          {
            __unkeyed-1 = "<leader>or";
            __unkeyed-2.__raw = ''function() require("dotfiles.pick_task")() end'';
            desc = "Run Task (git root)";
          }
          {
            __unkeyed-1 = "<leader>oR";
            __unkeyed-2 = "<cmd>OverseerRun<cr>";
            desc = "Run Task (overseer templates)";
          }
          {
            __unkeyed-1 = "<leader>ot";
            __unkeyed-2 = "<cmd>OverseerToggle<cr>";
            desc = "Toggle Task List";
          }
        ];
      };
    };

    lz-n.plugins = [
      {
        __unkeyed-1 = "ghlite.nvim";
        event = "DeferredUIEnter";
        after.__raw = ''function() require("ghlite").setup({}) end'';
      }
      # `go doc` をピッカーから引く．ピッカーは他と揃えて Snacks を使う
      {
        __unkeyed-1 = "godoc.nvim";
        cmd = "GoDoc";
        keys = [
          {
            __unkeyed-1 = "<leader>fd";
            __unkeyed-2 = "<cmd>GoDoc<cr>";
            desc = "Find Go Doc";
          }
        ];
        after.__raw = ''
          function()
            require("godoc").setup({
              picker = { type = "snacks" },
              adapters = {
                {
                  name = "go",
                  opts = {
                    -- パーサーは plugins/treesitter.nix で足している
                    get_syntax_info = function()
                      return { filetype = "godoc", language = "godoc" }
                    end,
                  },
                },
              },
            })
          end
        '';
      }
    ];
  };
}
