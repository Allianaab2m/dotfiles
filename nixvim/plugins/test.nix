{ pkgs, ... }:
let
  key = lhs: call: desc: {
    __unkeyed-1 = lhs;
    __unkeyed-2.__raw = ''function() require("neotest").${call} end'';
    inherit desc;
  };
in
{
  extraPlugins = with pkgs.vimPlugins; [
    # 読むだけで CursorHold を eventignore に入れるので，neotest と一緒に読む
    {
      plugin = FixCursorHold-nvim;
      optional = true;
    }
    neotest-golang
    neotest-vitest
    nvim-nio
    plenary-nvim
  ];

  plugins.neotest = {
    enable = true;
    settings = {
      adapters = [
        ''require("neotest-vitest")''
        ''require("neotest-golang")({ runner = require("dotfiles.go_runner")() })''
      ];
      consumers = {
        lens.__raw = ''require("config.neotest_lens")'';
        pretty_output.__raw = ''require("config.neotest_output")'';
      };
      # neotest 自身の float（サマリーから開く出力など）にも枠を付ける
      floating = {
        border = "rounded";
        max_width = 0.85;
        max_height = 0.8;
      };
      # 結果はレンズに出すので，サインカラムのアイコンは重複になる
      status.enabled = false;
    };
    lazyLoad.settings = {
      before.__raw = ''function() vim.cmd.packadd("FixCursorHold.nvim") end'';
      cmd = "Neotest";
      # テストファイルを開いた時点で読み込み，実行前からレンズ（config/neotest_lens.lua）を出す
      event = [
        "BufReadPost *_test.go"
        "BufReadPost *.test.ts,*.test.tsx,*.spec.ts,*.spec.tsx"
      ];
      keys = [
        (key "<leader>nn" "run.run()" "Run Nearest Test")
        (key "<leader>nf" ''run.run(vim.fn.expand("%"))'' "Run File Tests")
        (key "<leader>nl" "run.run_last()" "Run Last Test")
        (key "<leader>no" "pretty_output.open()" "Test Output")
        (key "<leader>ns" "summary.toggle()" "Test Summary")
      ];
    };
  };
}
