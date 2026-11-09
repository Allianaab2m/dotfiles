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

  opts = {
    keymap = {
      preset = "super-tab",
      -- copilot の ghost text が出ていればそれを確定する。メニューを開いている
      -- 間は ghost text を隠しているので、メニューの確定とは衝突しない。
      ["<Tab>"] = {
        function()
          local ok, suggestion = pcall(require, "copilot.suggestion")
          if ok and suggestion.is_visible() then
            suggestion.accept()
            return true
          end
        end,
        function(cmp)
          if cmp.snippet_active() then
            return cmp.accept()
          else
            return cmp.select_and_accept()
          end
        end,
        "snippet_forward",
        "fallback",
      },
    },

    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },

    completion = {
      ghost_text = { enabled = true },
      documentation = { auto_show = true },
      list = {
        selection = {
          preselect = function(ctx)
            return not require("blink.cmp").snippet_active({ direction = 1 })
          end,
          auto_insert = true
        }
      },
      menu = {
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
            }
          }
        }
      }
    }
  },
  opts_extend = { "sources.default" }
}
