{
  config,
  lib,
  pkgs,
  ...
}:
let
  id = "allianaab2m.beryl";
  dir = "${id}-0.1.0";
  extensions = "${config.home.homeDirectory}/.vscode-insiders/extensions";
in
{
  # VS Code Insiders に beryl のテーマ拡張を入れる．開発中の beryl.vim の clone の
  # extras/vscode を直接指すので，scripts/build.lua で再生成してウィンドウを再読み込みすれば反映される
  home.file.".vscode-insiders/extensions/${dir}".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/ghq/github.com/Allianaab2m/beryl.vim/extras/vscode";

  # VS Code は extensions.json に載っている拡張しか読まないので，無ければ登録する
  home.activation.vscodeBeryl = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    list="${extensions}/extensions.json"
    if [ -f "$list" ] && ! ${lib.getExe pkgs.jq} -e 'any(.[]; .identifier.id == "${id}")' "$list" >/dev/null; then
      tmp="$(mktemp)"
      ${lib.getExe pkgs.jq} --arg path "${extensions}/${dir}" --argjson now "$(date +%s)000" \
        '. + [{
          identifier: { id: "${id}" },
          version: "0.1.0",
          location: { "$mid": 1, path: $path, scheme: "file" },
          relativeLocation: "${dir}",
          metadata: { installedTimestamp: $now, source: "vsix", pinned: true }
        }]' "$list" > "$tmp"
      run mv "$tmp" "$list"
    fi
  '';
}
