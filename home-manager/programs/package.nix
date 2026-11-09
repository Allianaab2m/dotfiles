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
    pure-prompt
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
    uv
    typst
    graphviz
    tex-fmt
    google-cloud-sdk
    pulumi
    pulumi-esc
    pulumiPackages.pulumi-nodejs
    cloudflared
    tree-sitter
    stripe-cli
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
