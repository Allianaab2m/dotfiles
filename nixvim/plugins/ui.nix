{ pkgs, ... }:
let
  glyph = hex: builtins.fromJSON ''"\u${hex}"'';
  # PlemolJP35 Console NF に後から足した emela のロゴ（pkgs/plemoljp-nf-emela）．U+100000
  emela = {
    icon = builtins.fromJSON ''"\udbc0\udc00"'';
    color = "#32C8A9";
    name = "Emela";
  };
in
{
  # 配色は lua/dotfiles/colorscheme.lua が $NVIM_COLORSCHEME を見て選ぶ
  extraPlugins = [ pkgs.vimPlugins.catppuccin-nvim ];

  plugins = {
    web-devicons = {
      enable = true;
      settings = {
        override.ts = {
          icon = glyph "e8ca";
          color = "#3178C6";
          name = "Ts";
        };
        override_by_extension.emel = emela;
        override_by_filetype.emela = emela;
      };
    };

    bufferline = {
      enable = true;
      settings.options = {
        separator_style = "slant";
        always_show_bufferline = false;
        show_buffer_close_icons = false;
        show_close_icon = false;
        color_icons = true;
      };
      lazyLoad.settings.event = "UIEnter";
    };

    lualine = {
      enable = true;
      settings = {
        options.theme.__raw = ''vim.env.NVIM_COLORSCHEME == "beryl" and "beryl" or "auto"'';
        sections.lualine_x = [
          { __raw = ''function() return require("config.agent_follow").status() end''; }
          { __raw = ''require("dotfiles.lualine_lsp")''; }
        ];
      };
      lazyLoad.settings.event = "DeferredUIEnter";
    };

    nui.enable = true;
    notify = {
      enable = true;
      settings.top_down = false;
    };
    noice = {
      enable = true;
      settings.presets.command_palette.views.cmdline_popup = {
        position = {
          row = 8;
          col = "50%";
        };
        size = {
          width = 60;
          height = "auto";
        };
      };
      lazyLoad.settings.event = "DeferredUIEnter";
    };

    # winbar のパンくず（lua/dotfiles/winbar.lua）に使う
    navic = {
      enable = true;
      settings = {
        highlight = true;
        separator = " › ";
        depth_limit = 5;
        lsp.auto_attach = false;
      };
    };

    statuscol = {
      enable = true;
      settings = {
        bt_ignore = [
          "terminal"
          "nofile"
          "ddu-ff"
          "ddu-ff-filter"
        ];
        relculright = true;
        segments = [
          {
            sign = {
              namespace = [ "diagnostic" ];
              maxwidth = 1;
              colwidth = 2;
            };
          }
          {
            sign = {
              namespace = [ "MiniDiffViz" ];
              maxwidth = 1;
              colwidth = 1;
              wrap = true;
            };
          }
          { text = [ { __raw = ''require("statuscol.builtin").lnumfunc''; } ]; }
          { text = [ "│" ]; }
        ];
      };
      lazyLoad.settings.event = "DeferredUIEnter";
    };

    # Names the <leader> prefixes. The mappings themselves stay with the plugin or
    # module that owns them; only the group labels live here.
    which-key = {
      enable = true;
      settings = {
        preset = "helix";
        spec =
          let
            group = lhs: name: {
              __unkeyed-1 = lhs;
              group = name;
            };
          in
          [
            (group "<leader>c" "Claude" // { cond.__raw = ''vim.env.HERDR_ENV == "1"''; })
            (group "<leader>f" "Find")
            (group "<leader>k" "Kotlin")
            (group "<leader>l" "Lazygit / LSP")
            (group "<leader>m" "Markdown")
            (group "<leader>n" "Test")
            (group "<leader>r" "Review")
            (group "<leader>t" "Toggle")
            (group "<leader>x" "Trouble / Quickfix")
            (group "s" "Split")
          ];
      };
      lazyLoad.settings = {
        event = "DeferredUIEnter";
        keys = [
          {
            __unkeyed-1 = "<leader>?";
            __unkeyed-2.__raw = ''function() require("which-key").show({ global = false }) end'';
            desc = "Buffer Local Keymaps";
          }
        ];
      };
    };

    # LspAttach で読む．VeryLazy 相当だと，起動の速い LSP（emela など）の attach を取り逃がす
    tiny-inline-diagnostic = {
      enable = true;
      settings = {
        preset = "powerline";
        options.show_source.enabled = true;
      };
      luaConfig.post = "vim.diagnostic.config({ virtual_text = false })";
      lazyLoad.settings.event = "LspAttach";
    };
  };
}
