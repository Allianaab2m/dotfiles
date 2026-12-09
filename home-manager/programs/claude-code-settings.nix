{
  config,
  lib,
  pkgs,
  ...
}:
let
  jsonFormat = pkgs.formats.json { };
  patch = jsonFormat.generate "claude-code-settings-patch.json" config.dotfiles.claudeCode.settings;
  jq = lib.getExe pkgs.jq;
in
{
  options.dotfiles.claudeCode.settings = lib.mkOption {
    type = jsonFormat.type;
    default = { };
    description = ''
      switch のたびに ~/.claude/settings.json へ再帰マージするキー．
      settings.json は Claude Code 自身も書き換えるので symlink にはせず，ここに書いたキーだけを上書きする．
      複数のモジュール（dotfiles-work を含む）から書いた値はマージされる．
      ここからキーを消してもファイルからは消えない．配列はマージされず丸ごと置き換わる．
    '';
  };

  config.home.activation.claudeCodeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dir="${config.home.homeDirectory}/.claude"
    settings="$dir/settings.json"
    if [ -e "$settings" ] && ! ${jq} -e 'type == "object"' "$settings" >/dev/null 2>&1; then
      warnEcho "claudeCodeSettings: $settings が JSON オブジェクトではないのでマージしない"
    else
      run mkdir -p "$dir"
      tmp="$(mktemp "$dir/settings.json.XXXXXX")"
      { if [ -e "$settings" ]; then cat "$settings"; else echo '{}'; fi; } \
        | ${jq} --slurpfile patch ${patch} '. * $patch[0]' > "$tmp"
      if ! cmp -s "$tmp" "$settings"; then
        run chmod 644 "$tmp"
        run mv "$tmp" "$settings"
      fi
      rm -f "$tmp"
    fi
  '';
}
