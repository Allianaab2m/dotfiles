let
  key = mode: lhs: fn: desc: {
    __unkeyed-1 = lhs;
    __unkeyed-2.__raw = "function() ${fn} end";
    inherit mode desc;
  };
  picker = lhs: name: desc: {
    mode = "n";
    key = lhs;
    action.__raw = "function() Snacks.picker.${name}() end";
    options.desc = desc;
  };
in
{
  plugins = {
    snacks = {
      enable = true;
      settings = {
        lazygit = { };
        # vim.ui.select を snacks picker に置き換える（overseer の :OverseerRun 等で使う）
        picker = { };
        terminal = { };
      };
    };

    flash = {
      enable = true;
      settings.modes.char.jump_labels = true;
      lazyLoad.settings = {
        event = "DeferredUIEnter";
        keys = [
          # Not <CR><CR>: a mapping that starts with <CR> makes a lone <CR>
          # wait for a second key, which breaks jumping from quickfix.
          (key [ "n" "x" "o" ] "gs" ''require("flash").jump()'' "Flash")
          (key [ "n" "x" "o" ] "S" ''require("flash").treesitter()'' "Flash Treesitter")
          (key [ "o" ] "r" ''require("flash").remote()'' "Remote Flash")
          (key [ "o" "x" ] "R" ''require("flash").treesitter_search()'' "Treesitter Search")
          (key [ "c" ] "<c-s>" ''require("flash").toggle()'' "Toggle Flash Search")
        ];
      };
    };

    mini-bufremove = {
      enable = true;
      lazyLoad.settings.cmd = "Bdelete";
      luaConfig.post = ''
        vim.api.nvim_create_user_command("Bdelete", function()
          MiniBufremove.delete()
        end, {})
      '';
    };
    mini-cursorword = {
      enable = true;
      lazyLoad.settings.event = [
        "BufReadPost"
        "BufNewFile"
      ];
    };
    mini-files = {
      enable = true;
      lazyLoad.settings.keys = [
        (key [ "n" ] "<leader>e" ''require("mini.files").open()'' "Explorer")
      ];
    };
    mini-indentscope = {
      enable = true;
      settings = {
        symbol = "│";
        options.try_as_border = true;
      };
      lazyLoad.settings.event = [
        "BufReadPre"
        "BufNewFile"
      ];
    };
    mini-sessions.enable = true;
    mini-starter.enable = true;

    quicker = {
      enable = true;
      lazyLoad.settings.event = "DeferredUIEnter";
    };

    trouble = {
      enable = true;
      lazyLoad.settings = {
        cmd = "Trouble";
        keys = [
          {
            __unkeyed-1 = "<leader>xx";
            __unkeyed-2 = "<cmd>Trouble diagnostics toggle<cr>";
            desc = "Trouble Toggle";
          }
        ];
      };
    };
  };

  keymaps = [
    (picker "<leader><space>" "smart" "Smart Find Files")
    (picker "<leader>b" "buffers" "Buffers")
    (picker "<leader>/" "grep" "Grep")
    (picker "<leader>f" "files" "Find Files")
    (picker "<leader>ff" "files" "Find Files")
    (picker "<leader>fb" "buffers" "Buffers")
    (picker "<leader>fc" "commands" "Commands")
    (picker "<leader>fp" "projects" "Projects")
    (picker "<leader>fr" "recent" "Recent Files")
    {
      mode = "n";
      key = "<leader>lg";
      action.__raw = "function() Snacks.lazygit() end";
      options.desc = "Lazygit";
    }
  ];
}
