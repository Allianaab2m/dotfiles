{
  autoGroups."auto-last-position".clear = true;

  autoCmd = [
    {
      event = "BufReadPost";
      desc = "Auto jump to last position";
      group = "auto-last-position";
      callback.__raw = ''
        function(args)
          local position = vim.api.nvim_buf_get_mark(args.buf, [["]])
          local winid = vim.fn.bufwinid(args.buf)
          pcall(vim.api.nvim_win_set_cursor, winid, position)
        end
      '';
    }
    {
      event = "FileType";
      desc = "Conceal Effect idioms";
      pattern = [
        "typescript"
        "javascript"
        "typescriptreact"
      ];
      callback.__raw = ''
        function()
          local function ch(cp)
            return vim.fn.nr2char(cp)
          end
          local function rule(name, pat, cp)
            vim.cmd(string.format("syntax match %s /%s/ conceal cchar=%s", name, pat, ch(cp)))
          end

          local eff = [[\(Effect\.\)\@<=]]

          -- 既存
          rule("EffectPipe", [[\.pipe]], 0xF074)
          rule("VimEffectGeneric", [[Effect\ze\.]], 0x1D53C)
          rule("Yield", [[yield\*\s]], 0x2728)

          -- gen の function*
          rule("EffGenFn", [[\(\.gen(\)\@<=function\*]], 0x0192)

          -- モジュール名
          rule("ModLayer", [[Layer\ze\.]], 0x1D543)
          rule("ModSchema", [[Schema\ze\.]], 0x1D54A)
          rule("ModOption", [[Option\ze\.]], 0x1D546)
          rule("ModCause", [[Cause\ze\.]], 0x2102)

          -- Tag / Service
          rule("EffTag", [[\.\(Tag\|Service\)\@=\zs\(Tag\|Service\)\>]], 0xF02B)
        end
      '';
    }
    # Vim 標準のインデントスクリプトがない言語だけ treesitter に任せる
    {
      event = "FileType";
      pattern = [
        "nix"
        "moonbit"
      ];
      callback.__raw = ''
        function()
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      '';
    }
  ];
}
