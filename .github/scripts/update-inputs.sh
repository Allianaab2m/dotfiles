#!/usr/bin/env bash
# flake.lock の各 input を，待機日数だけ前の時点の branch 先端まで進める．
# 公開直後の版を避けて，乗っ取られた upstream に誰かが気づく時間を稼ぐ．
# すぐ最新が要るときは，手元で `nix flake update <input>` する．戻されることはない．
set -euo pipefail

cooldown_days() {
  case "$1" in
    llm-agents) echo 3 ;; # AI CLI は更新が速い
    *) echo 7 ;;
  esac
}

# days 日前の時点で branch が指していた commit．
# commit の日付は偽れるので，GitHub が記録した push の時刻で決める．
# その時点より後の最初の push の before が，求める commit になる．
tip_days_ago() {
  local repo=$1 branch=$2 days=$3 rev
  rev=$(gh api --paginate \
    "repos/$repo/activity?ref=refs/heads/$branch&time_period=week&direction=asc&per_page=100" |
    jq -rs --argjson days "$days" \
      'add // [] | map(select((.timestamp | fromdate) > now - $days * 86400)) | .[0].before // ""')
  # 期間内に push がなければ，今の先端がすでに十分古い
  [ -n "$rev" ] || rev=$(gh api "repos/$repo/commits/$branch" --jq .sha)
  echo "$rev"
}

args=()
while IFS='|' read -r name type owner repo ref current; do
  if [ "$type" != github ]; then
    echo "$name: github 以外の input には対応していない ($type)" >&2
    exit 1
  fi
  days=$(cooldown_days "$name")
  [ -n "$ref" ] || ref=$(gh api "repos/$owner/$repo" --jq .default_branch)
  rev=$(tip_days_ago "$owner/$repo" "$ref" "$days")
  if ! [[ $rev =~ ^[0-9a-f]{40}$ ]] || [[ $rev =~ ^0+$ ]]; then
    echo "$name: commit を決められない ($rev)" >&2
    exit 1
  fi
  # 手動で先に上げた input を巻き戻さない
  status=$(gh api "repos/$owner/$repo/compare/$current...$rev" --jq .status)
  echo "$name: ${current:0:7} -> ${rev:0:7} (${days} 日前, $status)" >&2
  if [ "$status" = ahead ]; then
    args+=("$name" --override-input "$name" "github:$owner/$repo/$rev")
  fi
done < <(jq -r '
  .nodes as $n | $n.root.inputs | to_entries[] | select(.value | type == "string")
  | $n[.value] as $i
  | [.key, $i.original.type, $i.original.owner, $i.original.repo, $i.original.ref // "", $i.locked.rev]
  | join("|")' flake.lock)

if [ ${#args[@]} -gt 0 ]; then
  nix flake update "${args[@]}"
fi
