{ config, ... }:
{
  # The prompt reads this through config/zsh/gh-pr-status.zsh; the symlink is so
  # it can also be run by hand.
  home.file.".local/bin/gh-pr-status".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/bin/gh-pr-status";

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
      acc = "pnpm acc";
      dot = "cd ~/dotfiles";
      rm = "echo 'rm is disabled. Use trash instead.'";
    };
    envExtra = ''
      . "$HOME/.cargo/env"

      export PATH="$HOME/.local/share/mise/shims:$PATH"
      export PATH="$PATH:/Users/alliana/.turso"
    '';
    initContent = ''
      autoload -U promptinit; promptinit
      prompt pure
      source ${config.home.homeDirectory}/dotfiles/config/zsh/gh-pr-status.zsh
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

      source /Users/alliana/.zsh/plugins/ni/ni.zsh

      # PROJECT IDをプロンプトの右側に表示
      is_first=true
      function gcp_project_id() {
        if [ -f "$HOME/.config/gcloud/active_config" ]; then
          gcp_profile=$(cat $HOME/.config/gcloud/active_config)
          project_id=$(awk '/project/{print $3}' $HOME/.config/gcloud/configurations/config_$gcp_profile)

          if "''${is_first}"; then
            is_first=false
            RPROMPT=''${RPROMPT}%F{039}''\'''\${project_id}'%f
          fi
        fi
      }
      autoload -Uz add-zsh-hook
      add-zsh-hook precmd gcp_project_id

      eval "$(direnv hook zsh)"
    '';
    zsh-abbr.abbreviations = {
      ga = "git add";
      gcm = "git commit";
      gsw = "git switch";
      gst = "git status";
      gush = "git push";
      gul = "git pull";
      g = "git";
    };
  };
}
