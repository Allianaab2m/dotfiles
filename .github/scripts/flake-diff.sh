#!/usr/bin/env bash
# usage: flake-diff.sh <old.lock> <new.lock> <old-packages.json> <new-packages.json>
# flake.lock の更新で変わる package と input を Markdown で出す
set -euo pipefail

echo "## package"
echo
if [ -s "$4" ]; then
  jq -rn --slurpfile a "$3" --slurpfile b "$4" '
    $a[0] as $a | $b[0] as $b
    | [($a + $b) | keys[] | select($a[.].version != $b[.].version)] as $names
    | if $names == [] then "版の変わる package はない．"
      else "| package | 前 | 後 |", "| --- | --- | --- |",
        ($names[] | ($b[.].changelog // "") as $url
          | "| \(if $url == "" then "`\(.)`" else "[`\(.)`](\($url))" end) | \($a[.].version // "なし") | \($b[.].version // "なし") |")
      end'
else
  echo "eval に失敗したので差分を出せない．\`flake / eval\` のログを見る．"
fi

echo
echo "## input"
echo
jq -rn --slurpfile a "$1" --slurpfile b "$2" '
  $a[0].nodes as $a | $b[0].nodes as $b
  | $b | keys[]
  | select($b[.].locked.type == "github" and $a[.].locked.rev != $b[.].locked.rev)
  | . as $n | $b[$n].locked as $l
  | if $a[$n].locked.rev then
      "- `\($n)`: [\($a[$n].locked.rev[:7])...\($l.rev[:7])](https://github.com/\($l.owner)/\($l.repo)/compare/\($a[$n].locked.rev)...\($l.rev))"
    else "- `\($n)`: 追加 \($l.rev[:7])" end'
