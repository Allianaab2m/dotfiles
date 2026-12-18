--@type LazySpec
return {
  "saghen/blink.cmp",
  cond = not is_vscode(),
  event = "VeryLazy",
  dependencies = {
    "rafamadriz/friendly-snippets",
    "xzbdmw/colorful-menu.nvim",
  },

  version = "1.*",

  -- VSCode と同じ補完の操作感にする。
  --   - 打つとメニューが開き、1 番目の候補に常にフォーカスがある
  --   - <Tab> / <CR> で確定。↑↓ / <C-n> <C-p> で移動（移動しても文字は入らない）
  --   - スニペットの中でも、メニューが出ていれば <Tab> は確定、出ていなければ次の
  --     プレースホルダーへ
  opts = {
    keymap = {
      -- <Tab>: 確定 → スニペットの次へ → タブ文字、の順。<S-Tab>: スニペットの前へ
      preset = "super-tab",
      ["<Tab>"] = {
        -- copilot の ghost text が出ていればそれを確定する（copilot.lua を有効に戻したとき用）。
        -- メニューを開いている間は ghost text を隠しているので、メニューの確定とは衝突しない。
        function()
          local ok, suggestion = pcall(require, "copilot.suggestion")
          if ok and suggestion.is_visible() then
            suggestion.accept()
            return true
          end
        end,
        "accept",
        "snippet_forward",
        "fallback",
      },
      ["<CR>"] = {
        "accept",
        -- Markdown の箇条書きを続ける。blink がバッファローカルの <CR> を張り直すので ftplugin ではなくここで呼ぶ
        function()
          return require("config.markdown_list").cr()
        end,
        "fallback",
      },
      -- 何もないところから補完を開く。プリセットの <C-space> は macOS の入力ソース切り替えに取られる
      ["<C-n>"] = { "select_next", "show" },
    },

    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },

    completion = {
      ghost_text = { enabled = true },
      documentation = { auto_show = true },
      list = {
        selection = {
          preselect = true,
          auto_insert = false,
        },
      },
      menu = {
        -- プレースホルダーを選んでいるだけ（select モード）のときはメニューを出さない。
        -- まだ何も打っていないので、出ても <Tab> の行き先（確定かジャンプか）が紛らわしいだけ。
        -- 打ち始めれば insert モードになり、いつもどおり開く
        auto_show = function()
          return vim.api.nvim_get_mode().mode ~= "s"
        end,
        draw = {
          columns = { { "kind_icon" }, { "label", gap = 1 } },
          components = {
            label = {
              text = function(ctx)
                return require("colorful-menu").blink_components_text(ctx)
              end,
              highlight = function(ctx)
                return require("colorful-menu").blink_components_highlight(ctx)
              end,
            },
          },
        },
      },
    },
  },
  opts_extend = { "sources.default" },
}
