{ pkgs, extraVimPlugins, ... }:
let
  inHerdr.__raw = ''function() return vim.env.HERDR_ENV == "1" end'';
  key = mode: lhs: rhs: desc: {
    __unkeyed-1 = lhs;
    __unkeyed-2 = rhs;
    inherit mode desc;
  };
  splits =
    mode: lhs: fn: desc:
    key mode lhs { __raw = ''function() require("herdr-splits").${fn}() end''; } desc;
  nt = splits [
    "n"
    "t"
  ];
  n = splits [ "n" ];
in
{
  extraPlugins = [
    pkgs.vimPlugins.claudecode-nvim
    {
      plugin = extraVimPlugins.herdr-agents-nvim;
      optional = true;
    }
    {
      plugin = pkgs.vimPlugins.herdr-splits-nvim;
      optional = true;
    }
  ];

  plugins.lz-n.plugins = [
    # Claude Code runs in a herdr sibling pane, but keeps claudecode.nvim's IDE
    # connection to this Neovim (selection, diagnostics, file mentions, diff
    # review). The bridge matches panes by IDE port, not by geometry.
    {
      __unkeyed-1 = "herdr-agents.nvim";
      enabled = inHerdr;
      # The env makes the Claude pane treat this Neovim as its editor and lets
      # the PostToolUse hook (config/bin/claude-nvim-follow) and nvim-review find
      # this instance through $NVIM_OPEN_SOCK.
      after.__raw = ''
        function()
          require("herdr-agents").setup({
            claude = { enabled = true, opts = { env = require("config.herdr").env() } },
            codex = { enabled = false },
            pi = { enabled = false },
          })
        end
      '';
      keys = [
        (key "n" "<leader>cc" {
          __raw = ''function() require("herdr-agents").open("claude") end'';
        } "Claude: open in herdr pane")
        (key "n" "<leader>cf" {
          __raw = ''function() require("herdr-agents").focus("claude") end'';
        } "Claude: focus pane")
        (key [ "n" "x" ] "<leader>cs" "<cmd>ClaudeHerdrSendSelection<cr>" "Claude: send selection")
        (key "n" "<leader>cd" "<cmd>ClaudeHerdrSendDiagnostics<cr>" "Claude: send diagnostics")
        (key "n" "<leader>ci" {
          __raw = ''function() vim.print(require("herdr-agents").status("claude")) end'';
        } "Claude: pane/IDE status")
      ];
    }

    # One key family for Neovim windows and herdr panes.
    # The herdr side needs `herdr plugin install lmilojevicc/herdr-splits.nvim`
    # plus the matching [[keys.command]] entries in ~/.config/herdr/config.toml.
    {
      __unkeyed-1 = "herdr-splits.nvim";
      enabled = inHerdr;
      after.__raw = ''
        function()
          require("herdr-splits").setup({
            at_edge = "wrap",
            ignored_filetypes = {
              "snacks_dashboard",
              "snacks_picker_list",
              "snacks_terminal",
              "trouble",
              "qf",
            },
          })
        end
      '';
      # Mapped for terminal buffers as well, so leaving an embedded terminal
      # reaches the neighbouring herdr pane instead of stopping at Neovim's edge.
      keys = [
        (nt "<C-h>" "move_cursor_left" "Go to Left Window/Pane")
        (nt "<C-j>" "move_cursor_down" "Go to Lower Window/Pane")
        (nt "<C-k>" "move_cursor_up" "Go to Upper Window/Pane")
        (nt "<C-l>" "move_cursor_right" "Go to Right Window/Pane")
        # <C-w>hjkl cross into herdr panes too. Normal mode only: in a terminal
        # <C-w> is the shell's word delete.
        (n "<C-w>h" "move_cursor_left" "Go to Left Window/Pane")
        (n "<C-w>j" "move_cursor_down" "Go to Lower Window/Pane")
        (n "<C-w>k" "move_cursor_up" "Go to Upper Window/Pane")
        (n "<C-w>l" "move_cursor_right" "Go to Right Window/Pane")
        (nt "<M-h>" "resize_left" "Resize Left")
        (nt "<M-j>" "resize_down" "Resize Down")
        (nt "<M-k>" "resize_up" "Resize Up")
        (nt "<M-l>" "resize_right" "Resize Right")
      ];
    }
  ];
}
