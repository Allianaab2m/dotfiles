--@type LazySpec
return {
  "saghen/blink.cmp",
  cond = not is_vscode(),
  event = "VeryLazy",
  dependencies = {
    "rafamadriz/friendly-snippets",
    "xzbdmw/colorful-menu.nvim",
    { "giuxtaposition/blink-cmp-copilot", dependencies = { "zbirenbaum/copilot.lua" } },
  },

  version = "1.*",

  opts = {
    keymap = { preset = "super-tab" },

    sources = {
      -- copilot は ghost text ではなく補完メニューの一項目として出す。
      -- copilot.lua 側の suggestion は無効にしてあるので <Tab> と ghost text は競合しない。
      default = { "lsp", "path", "snippets", "buffer", "copilot" },
      providers = {
        copilot = {
          name = "copilot",
          module = "blink-cmp-copilot",
          score_offset = 100,
          async = true,
        },
      },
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
