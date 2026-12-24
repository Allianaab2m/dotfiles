let
  all =
    ft: names:
    builtins.listToAttrs (
      map (name: {
        inherit name;
        value = ft;
      }) names
    );
in
{
  filetype = {
    extension = {
      jax = "help";
      zon = "zig";
      mdx = "markdown";
      emel = "emela";
      mbt = "moonbit";
      mbti = "moonbit";
    };
    filename = {
      ".envrc" = "sh";
      "tsconfig.json" = "jsonc";
      "mdx" = "markdown";
    }
    # buf の LSP（buf_ls）はこの filetype で設定ファイルも扱う．自動では判定されない
    // all "buf-config" [
      "buf.yaml"
      "buf.gen.yaml"
      "buf.policy.yaml"
      "buf.lock"
    ];
    pattern =
      all "gitconfig" [
        ".*/%.git/config"
        ".*/%.git/.*%.conf"
        ".*/git/config"
        ".*/git/.*%.conf"
      ]
      // all "gitignore" [
        ".*/%.git/ignore"
        ".*/git/ignore"
      ]
      // all "sshconfig" [
        ".*/%.ssh/config"
        ".*/%.ssh/.*%.conf"
        ".*/ssh/.*%.conf"
      ]
      // all "sh" [
        ".*/env.development"
        ".*/env.production"
        ".*/env.staging"
        ".*/env.local"
        ".*/%.env%.local"
        ".*/%.env%.development"
        ".*/%.env%.production"
        ".*/%.env%.staging"
      ]
      // all "dockerfile" [ ".*/Dockerfile.*" ];
  };

  plugins.treesitter.languageRegister = {
    # Markdown のコードブロックは ```emel と拡張子で書くことが多いので emela パーサーに回す
    emela = "emel";
    # buf の設定ファイルは中身が YAML
    yaml = "buf-config";
  };
}
