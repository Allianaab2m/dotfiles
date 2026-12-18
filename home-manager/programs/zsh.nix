{
  config,
  dotfiles,
  hostName,
  lib,
  ...
}:
{
  # The prompt reads this through config/zsh/gh-pr-status.zsh; the symlink is so
  # it can also be run by hand.
  home.file.".local/bin/gh-pr-status".source = dotfiles.link "config/bin/gh-pr-status";

  # mkcert の CA を既定の ~/Library/Application Support から移す。
  # 未設定のシェルで mkcert を叩くと旧パスに別の CA が作られるので，常に設定しておく
  home.sessionVariables.CAROOT = "${config.home.homeDirectory}/.local/share/mkcert";

  home.sessionPath = [
    # Node や pnpm などの言語ツールチェーンは mise で入れる
    "${config.home.homeDirectory}/.local/share/mise/shims"
    "${config.home.homeDirectory}/.cargo/bin"
  ];

  # catppuccin の配色は 16 進の色を直接使うので外し，ターミナルの 16 色（beryl）に従わせる
  catppuccin.zsh-syntax-highlighting.enable = false;

  programs.zsh = {
    enable = true;
    autocd = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    zsh-abbr.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      cat = "bat";
      grep = "rg";
      ls = "eza --icons always --classify always";
      la = "eza --icons always --classify always --all";
      ll = "eza --icons always --long --all --git";
      tree = "eza --icons always --classify always --tree --git-ignore";
      dot = "cd ~/dotfiles";
      rm = "echo 'rm is disabled. Use trash instead.'";
    };
    # ~/.local/bin にはインストーラが置いた claude などがあるので，Nix の版より後ろに置く
    # hm-session-vars.sh は一度読むと目印を export して以降を飛ばすので，switch 前から
    # 動いている herdr などの子の shell には新しい sessionPath が入らない．目印を消して
    # 今の世代のものを毎回読み直し，重なった PATH は typeset -U で畳む
    envExtra = ''
      unset __HM_SESS_VARS_SOURCED
      . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
      typeset -U path
      export PATH="$PATH:$HOME/.local/bin"
    '';
    initContent = lib.mkMerge [
      # zsh-abbr は起動のたびに $TMPDIR/zsh-job-queue/zsh-abbr/ にジョブを置き，自分が一番古くなるまで待つ．
      # 起動途中で落ちたシェル（開いた直後に閉じたペインなど）のジョブが残ると，それが古くなるまで
      # 新しいシェルが待たされる．既定の 30 秒だとハングに見えるので短くする．
      # 初期化は 1 本 0.1 秒もかからず，10 本同時に開いても 1 秒ほどで終わるので 3 秒で足りる．
      # 変数は zsh-abbr を読み込むときに読まれるので，プラグインより前（mkOrder 500）に置く
      (lib.mkOrder 500 ''
        JOB_QUEUE_TIMEOUT_AGE_SECONDS=3
      '')
      ''
        source ${dotfiles.root}/config/zsh/gh-pr-status.zsh
        source ${dotfiles.root}/config/zsh/prompt-dir.zsh
        source ${dotfiles.root}/config/zsh/dekit-runner.zsh
        function _fzf_cd_ghq() {
          FZF_DEFAULT_OPTS="''${FZF_DEFAULT_OPTS} --reverse --height=50%"
          local root="$(ghq root)"
          local repo="$(ghq list | fzf --preview="ls -AF --color=always ''${root}/{1}")"
          local dir="''${root}/''${repo}"
          [ -n "''${dir}" ] && cd "''${dir}"
          zle accept-line
          zle reset-prompt
        }

        clone() {
          command -v ghq || return 1
          ghq get --partial blobless "$1"
          local target
          target=$(echo "$1" | sed -r 's;https?://[^/]+|\.git$;;')
          local dir
          dir=$(ghq list | grep --color=never --fixed-strings "$target")
          [ -n "$dir" ] && cd "$(ghq root)/$dir" || return
          git dead
          git single
        }

        zle -N _fzf_cd_ghq
        bindkey "^g" _fzf_cd_ghq

        [ -f "$HOME/.zsh/plugins/ni/ni.zsh" ] && source "$HOME/.zsh/plugins/ni/ni.zsh"
      ''
    ];
    zsh-abbr.abbreviations = {
      ga = "git add";
      gcm = "git commit";
      gsw = "git switch";
      gst = "git status";
      gush = "git push";
      gul = "git pull";
      g = "git";
      # 差分を見てから適用するか選ぶ．-H は LocalHostName と flake の名前が違うので明示する
      sw = "nh darwin switch -H ${hostName} --ask --diff always";
      up = "nh darwin switch -H ${hostName} -u --ask --diff always";
    };
  };
}
