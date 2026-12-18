{ pkgs, ... }:
let
  # CLI Tools
  misc = with pkgs; [
    fd
    ripgrep
    fzf
    tree
    eza
    which
    ghq
    fastfetch
    go-task
    jq
    _1password-cli
    curl
    unzip
    wget
    lefthook
    viu
    yt-dlp
    ffmpeg
    gnupg
    zbar
    ghostscript
    yubikey-manager
    yubico-piv-tool
    openssh
    keybase
    rclone
  ];
  # Language runtimes
  dev = with pkgs; [
    # C/C++
    gcc
    go
    # goimports（conform で Go を整形する。golangci の設定が無いリポジトリ用）
    gotools
    uv
    typst
    graphviz
    cloudflared
    tree-sitter
    wireguard-tools
  ];
  # Language server, formatter
  lsp = with pkgs; [
    vtsls
    nil
    nixfmt
    lua-language-server
    vscode-json-languageserver
    typos-lsp
  ];
  llm = with pkgs; [
    llm-agents.ccusage
    llm-agents.claude-code
    llm-agents.codex
    llm-agents.herdr
    llm-agents.hunk
    llm-agents.pi
  ];
in
{
  home.packages = misc ++ dev ++ lsp ++ llm;
}
