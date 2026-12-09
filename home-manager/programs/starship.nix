{ lib, ... }:
let
  # config/bin/gh-pr-status がキャッシュに書く色．ここに無い色は表示されないので，
  # あちらに色を足したらここにも足す
  ghPrStatusColours = [
    "114"
    "141"
    "203"
    "215"
    "242"
  ];
  ghPrStatusVars = map (c: "GH_PR_STATUS_${c}") ghPrStatusColours;
in
{
  # catppuccin の配色は 16 進の色を直接使うので外し，ターミナルの 16 色（beryl）に従わせる
  catppuccin.starship.enable = false;

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      # 大きいリポジトリで遅いモジュールに表示ごと待たされないよう，既定の 500ms より短くする
      command_timeout = 300;
      # 言語のバージョンなどは表示のたびにコマンドを起動して遅いので，使うものだけ並べる
      # $env_var だと全部の env_var が定義順不定で並ぶので，1 つずつ置く
      format = lib.concatStrings (
        [
          "\${env_var.PROMPT_DIR}"
          "$git_state"
          "$git_status"
        ]
        ++ map (name: "\${env_var.${name}}") ghPrStatusVars
        ++ [
          "$aws"
          "$cmd_duration"
          "$line_break"
          "$character"
        ]
      );
      # ブランチ名は worktree だと長いので右に置く．幅が足りなければ zsh が右側ごと消す
      # dekit の起動元は config/zsh/dekit-runner.zsh が DEKIT_RUNNER_* に入れる
      right_format = "$git_branch\${env_var.DEKIT_RUNNER_HERE}\${env_var.DEKIT_RUNNER_ELSEWHERE}\${env_var.DEKIT_RUNNER_STOPPED}$gcloud";

      cmd_duration.min_time = 5000;
      git_branch = {
        # remote_branch は大抵 branch と同じ名前で長さが倍になるだけなので出さない
        format = "[$symbol$branch]($style)";
        truncation_length = 24;
        truncation_symbol = "…";
      };
      gcloud = {
        format = "( [$project]($style))";
        style = "39";
      };

      # config/zsh/gh-pr-status.zsh が GH_PR_STATUS_<色> に PR と CI の状態を入れる．
      # env_var は色を変えられないので，色ごとにモジュールを分ける
      env_var =
        lib.genAttrs ghPrStatusVars (name: {
          variable = name;
          format = "[$env_value]($style) ";
          style = lib.removePrefix "GH_PR_STATUS_" name;
        })
        // {
          # config/zsh/prompt-dir.zsh が作る．worktree でも本来のリポジトリ名から始まる
          PROMPT_DIR = {
            variable = "PROMPT_DIR";
            format = "[$env_value]($style) ";
            style = "bold cyan";
          };
        }
        # 手元の worktree で起動中・別の worktree で起動中・停止中
        // lib.mapAttrs
          (name: style: {
            variable = name;
            format = " [$env_value]($style)";
            inherit style;
          })
          {
            DEKIT_RUNNER_HERE = "green";
            DEKIT_RUNNER_ELSEWHERE = "bold yellow";
            DEKIT_RUNNER_STOPPED = "242";
          };
    };
  };
}
