{ pkgs, ... }:
let
  # CLI Tools
  misc = with pkgs; [
    delta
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
    xdg-utils
    wget
    zellij
    lefthook
    postgresql
    viu
    yt-dlp
    ffmpeg
    gnupg
    zbar
    ghostscript
    pure-prompt
    nh
  ];
  # Language runtimes
  dev = with pkgs; [
    # C/C++
    gcc
    go
    uv
    typst
    graphviz
    jdk
    turso-cli
    # mise
    tex-fmt
    coursier
    sleek
    google-cloud-sdk
    pulumi
    pulumi-esc
    pulumiPackages.pulumi-nodejs
    cloudflared
    tree-sitter
    stripe-cli
    # opencode
    wireguard-tools
    # release-plz
  ];
  # Language server, formatter
  lsp = with pkgs; [
    vtsls
    pyright
    black
    isort
    nil
    nixfmt
    lua-language-server
    vscode-json-languageserver
    typos-lsp
  ];
  llm = with pkgs; [
    llm-agents.claude-code
    llm-agents.codex
    llm-agents.herdr
    llm-agents.hunk
    llm-agents.tuicr
    llm-agents.pi
  ];
in
{
  home.packages = misc ++ dev ++ lsp ++ llm;
}
