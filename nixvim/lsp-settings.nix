# config/nvim/after/lsp の値だけの設定を移したもの．lsp.nix が読む
{
  fallow = {
    config = {
      cmd = [ "fallow-lsp" ];
      filetypes = [
        "javascript"
        "typescript"
        "javascriptreact"
        "typescriptreact"
      ];
      root_markers = [
        ".fallowrc.json"
        "package.json"
        ".git"
      ];
    };
  };
  gopls = {
    config = {
      settings = {
        gopls = {
          hints = {
            assignVariableTypes = true;
            compositeLiteralFields = true;
            compositeLiteralTypes = true;
            constantValues = true;
            functionTypeParameters = true;
            ignoredError = true;
            parameterNames = true;
            rangeVariableTypes = true;
          };
          semanticTokens = true;
          templateExtensions = [ "tmpl" ];
        };
      };
    };
  };
  jsonls = {
    config = {
      filetypes = [
        "json"
        "jsonc"
        "json5"
      ];
    };
  };
  rust_analyzer = {
    config = {
      settings = {
        rust-analyzer = {
          cargo = {
            allFeatures = true;
            buildScripts = {
              enable = true;
            };
            loadOutDirsFromCheck = true;
          };
          checkOnSave = {
            command = "clippy";
            extraArgs = [
              "--all"
              "--"
              "-W"
              "clippy::all"
            ];
          };
          completion = {
            autoimport = {
              enable = true;
            };
            callable = {
              snippets = "fill_arguments";
            };
            fullFunctionSignatures = {
              enable = true;
            };
            postfix = {
              enable = true;
            };
            privateEditable = {
              enable = true;
            };
          };
          diagnostics = {
            enable = true;
            experimental = {
              enable = true;
            };
            styleLints = {
              enable = true;
            };
          };
          hover = {
            actions = {
              debug = {
                enable = true;
              };
              enable = true;
              gotoTypeDef = {
                enable = true;
              };
              implementations = {
                enable = true;
              };
              references = {
                enable = true;
              };
              run = {
                enable = true;
              };
            };
            documentation = {
              enable = true;
              keywords = {
                enable = true;
              };
            };
            links = {
              enable = true;
            };
          };
          imports = {
            granularity = {
              group = "module";
            };
            prefix = "self";
          };
          inlayHints = {
            bindingModeHints = {
              enable = true;
            };
            chainingHints = {
              enable = true;
            };
            closureCaptureHints = {
              enable = true;
            };
            closureReturnTypeHints = {
              enable = "with_block";
            };
            discriminantHInts = {
              enable = "fieldless";
            };
            enable = true;
            expressionAdjustmentHints = {
              enable = "reborrow";
            };
            lifetimeElisionHInts = {
              enable = "skip_trival";
              useParameterNames = true;
            };
            maxLength = 25;
            parameterHints = {
              enable = true;
            };
            rangeExclusiveHints = {
              enable = true;
            };
            typeHints = {
              enable = true;
              hideClosureInitialization = true;
            };
          };
          lens = {
            debug = {
              enable = true;
            };
            enable = true;
            implementations = {
              enable = true;
            };
            references = {
              adt = {
                enable = true;
              };
              enable = true;
              method = {
                enable = true;
              };
              trait = {
                enable = true;
              };
            };
            run = {
              enable = true;
            };
          };
          procMacro = {
            attributes = {
              enable = true;
            };
            enable = true;
          };
          semanticHighlighting = {
            operator = {
              specialization = {
                enable = true;
              };
            };
            punctuation = {
              enable = true;
              specialization = {
                enable = true;
              };
            };
            strings = {
              enable = true;
            };
          };
          typing = {
            autoClosingAngleBrackkets = {
              enable = true;
            };
          };
          workspace = {
            symbol = {
              search = {
                kind = "all_symbols";
              };
            };
          };
        };
      };
    };
  };
  vtsls = {
    config = {
      settings = {
        vtsls = {
          autoUseWorkspaceTsdk = true;
        };
      };
    };
  };
}
