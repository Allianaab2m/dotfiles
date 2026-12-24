{ pkgs, ... }:
let
  raw = code: { __raw = code; };
  fmt = name: raw ''require("dotfiles.formatting").${name}'';
in
{
  # PATH の末尾に足す．プロジェクトの devShell や mise の版があればそちらが勝つ
  extraPackagesAfter = with pkgs; [
    stylua
    nixfmt
    gotools
    delta
  ];

  plugins = {
    # lualine も require するので遅延させない
    conform-nvim = {
      enable = true;
      settings = {
        formatters = {
          # 設定ファイルは実行時のディレクトリから上に探されるので，設定のあるディレクトリで動かす
          golangci-lint.cwd = raw ''function(_, ctx) return require("dotfiles.formatting").golangci_root(ctx) end'';
          moon_fmt = {
            command = "moon";
            args = [
              "fmt"
              "$FILENAME"
            ];
            stdin = false;
          };
          # 標準入力を読まずファイルを直接書き換える CLI なので，一時ファイル経由（stdin = false）で渡す
          sqltools = {
            command = "deno";
            args = [
              "run"
              "--allow-read"
              "--allow-write"
              (raw ''require("dotfiles.formatting").sqltools_url'')
              "--"
              "$FILENAME"
            ];
            stdin = false;
          };
        };
        formatters_by_ft = {
          lua = [ "stylua" ];
          javascript = fmt "web";
          javascriptreact = fmt "web";
          typescript = fmt "web";
          typescriptreact = fmt "web";
          json = fmt "web";
          jsonc = fmt "web";
          html = [ "prettier" ];
          css = [ "prettier" ];
          markdown = [ "prettier" ];
          gleam = [ "gleam" ];
          moonbit = [ "moon_fmt" ];
          kotlin = [ "ktlint" ];
          proto = [ "buf" ];
          sql = fmt "sql";
          go = fmt "go";
        };
        format_on_save = fmt "format_on_save";
      };
    };

    lint = {
      enable = true;
      # 既定の BufWritePost は遅延ロード前の lint を呼んで落ちる．autocmd は dotfiles.lint が張る
      autoCmd = null;
      lazyLoad.settings = {
        ft = "kotlin";
        after = ''function() require("dotfiles.lint") end'';
      };
    };
  };
}
