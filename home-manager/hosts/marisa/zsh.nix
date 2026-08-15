{
  programs.zsh = {
    envExtra = ''
      export PATH=$PATH:/Users/alliana/.local/bin
      export PATH=$PATH:/Users/alliana/Library/Android/sdk/platform-tools
      export PATH=$PATH:/opt/homebrew/bin
      export PNPM_HOME=/Users/alliana/Library/pnpm
      export PATH=$PATH:$PNPM_HOME
      export PATH=$PATH:/Users/alliana/Library/Application\ Support/Coursier/bin
      export PATH=$PATH:/Users/alliana/.moon/bin
      export PATH=/Users/alliana/.opencode/bin:$PATH
      export PATH=/Users/alliana/.emela/bin:$PATH

      # source /opt/homebrew/Caskroom/gcloud-cli/latest/google-cloud-sdk/path.zsh.inc
      # source /opt/homebrew/Caskroom/gcloud-cli/latest/google-cloud-sdk/completion.zsh.inc
    '';
  };
}
