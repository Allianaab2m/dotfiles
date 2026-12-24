# Nixvim 版の Neovim（移行中）

`config/nvim`（lazy.nvim）の設定を [Nixvim](https://github.com/nix-community/nixvim) に移している。
常用の `nvim` は今までどおり `config/nvim` を読む。こちらは別のコマンドとして試す。

```sh
nix run .#nixvim -- <file>              # 起動
nix build .#checks.aarch64-darwin.nixvim --no-link # エラー無しで起動するかの確認
$(nix build .#nixvim --no-link --print-out-paths)/bin/nixvim-print-init # 生成された init.lua を見る
```

`~/.local/share/nvim`・`~/.local/state/nvim`（セッション、shada、mason）は常用の nvim と共有する。

## 構成

| ファイル | 中身 |
| -- | -- |
| `options.nix` `keymaps.nix` `autocmds.nix` `filetype.nix` | プラグインに依らない設定 |
| `lsp.nix` `lsp-settings.nix` | 言語サーバー、診断、LSP のキーマップ |
| `plugins/` | プラグインの設定。遅延ロードは lz.n |
| `pkgs/` | nixpkgs に無いプラグインと tree-sitter の grammar |
| `shared-lua.nix` | `config/nvim` の Lua をそのまま読み込む一覧 |
| `lua/dotfiles/` | Nix に書くと読みづらい処理（formatter の選択、task の picker など） |

処理が主体の Lua（`review`、`agent_follow`、`herdr` など）と `ftplugin/`、関数を含む `after/lsp/` は、
`config/nvim` にあるものを両方から使う。直すのは 1 か所でよい。
値だけの設定（オプション、キーマップ、プラグインの opts）は Nix に写したので、移行が終わるまでは両方を直す。

## 今の nvim と違うところ

- **プラグインの版は `flake.lock` の Nixvim が決める。** `:Lazy update` は無い。`pkgs/` のものは `rev` と `hash` を手で上げる
- **Neovim の版が違う。** Nixvim が検証している nixpkgs のものになる（今は 0.12.6）。
  常用の nvim の `:terminal` から起動すると `VIMRUNTIME` を引き継いで壊れるので、`env -u VIMRUNTIME` を付ける
- 設定を変えたら `nix run` し直す。`config/nvim` のように保存してすぐ反映はされない
- emela の grammar は手元の checkout ではなく、固定した commit からビルドする
- `beryl` は今までどおり手元の clone を読む。clone が無いホストでは `catppuccin-mocha` になる

## まだ移していないもの

- `:Keymaps`（`keymap_admin.lua`）。設定の Lua を走査して書き換える画面なので、Nix で書いた設定では働かない
- VSCode から使うときの分岐（`is_vscode()`）
- `enabled = false` だったプラグイン（0x96f, copilot, fidget, gitsigns, moonbit, oil, penumbra）
- mason で入れているツール（ktlint など）。今は `~/.local/share/nvim/mason` のものを使う
- `~/.config/nvim-local/lua/local_plugin/` は `intellij-lsp` の `opts` だけを読む

## 切り替えるとき

1. `home-manager/programs/neovim.nix` の `programs.neovim` を、`packages.aarch64-darwin.nixvim` に置き換える
2. `shared-lua.nix` が指しているファイルを `nixvim/` に移し、`config/nvim` を消す
3. `config/nvim/lua/config/herdr.lua` の `resolve_shim()` は `~/.config/nvim` のリンク先から `nvim-open` を探しているので、PATH から引くように直す
