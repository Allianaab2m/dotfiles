{ lib, ... }:
# Karabiner-Elements の設定を Nix で書き，karabiner.json を生成する（本体は brew.nix の cask）．
# GUI で変えた設定は karabiner.json のリンクを実ファイルに置き換えるだけで，次の switch で
# ここの内容に戻る．設定を変えるときは GUI ではなくこのファイルを直す．
let
  # ---- ルールを短く書くための部品 ----

  # 押したキー．mandatory は必須の修飾キー，optional は押されていても構わない修飾キー
  from =
    key_code:
    {
      mandatory ? [ ],
      optional ? [ ],
    }:
    {
      inherit key_code;
    }
    // lib.optionalAttrs (mandatory != [ ] || optional != [ ]) {
      modifiers =
        lib.optionalAttrs (mandatory != [ ]) { inherit mandatory; }
        // lib.optionalAttrs (optional != [ ]) { inherit optional; };
    };

  # 送るキー
  key =
    key_code: modifiers:
    { inherit key_code; } // lib.optionalAttrs (modifiers != [ ]) { inherit modifiers; };

  basic = attrs: { type = "basic"; } // attrs;
  rule = description: manipulators: { inherit description manipulators; };

  setVar = name: value: { set_variable = { inherit name value; }; };
  appIs = ids: {
    type = "frontmost_application_if";
    bundle_identifiers = ids;
  };
  appIsNot = ids: {
    type = "frontmost_application_unless";
    bundle_identifiers = ids;
  };

  slack = "com.tinyspeck.slackmacgap";
  ghostty = "^com\\.mitchellh\\.ghostty$";

  # ⌘ + 矢印でメディア操作
  media =
    arrow: action: description:
    rule description [
      (basic {
        from = from arrow {
          mandatory = [ "left_command" ];
          optional = [
            "caps_lock"
            "option"
          ];
        };
        to = [ (key action [ ]) ];
      })
    ];

  # Ctrl + hjkl を矢印に（Ghostty では Ctrl のまま）
  vimArrow =
    letter: arrow:
    basic {
      from = from letter {
        mandatory = [ "left_control" ];
        optional = [ "any" ];
      };
      to = [ (key arrow [ ]) ];
      conditions = [ (appIsNot [ ghostty ]) ];
    };

  # ⌘ を単独で押したときだけ 英数 / かな
  commandAlone =
    command: lang:
    basic {
      from = from command { optional = [ "any" ]; };
      to = [ (key command [ ]) ];
      to_if_alone = [ (key lang [ ]) ];
      parameters."basic.to_if_held_down_threshold_milliseconds" = 100;
    };

  cmdQ = from "q" {
    mandatory = [ "command" ];
    optional = [ "caps_lock" ];
  };
  cmdQTapped = "⌘Q TAPPED";

  # ---- ルール（上にあるものが優先される） ----
  rules = [
    (rule "Disable ⌘ W (close window) in Slack" [
      (basic {
        from = from "w" {
          mandatory = [ "command" ];
          optional = [ "any" ];
        };
        to = [ ];
        conditions = [ (appIs [ slack ]) ];
      })
    ])

    (media "right_arrow" "fastforward" "Command + Right to fastforward")
    (media "down_arrow" "play_or_pause" "Command + Down to Play/Stop")
    (media "left_arrow" "rewind" "Command + Left to rewind")

    (rule "改行" [
      (basic {
        from = from "o" {
          mandatory = [ "left_control" ];
          optional = [ "any" ];
        };
        to = [
          (key "e" [ "left_control" ])
          (key "return_or_enter" [ ])
        ];
      })
    ])

    (rule "⌘Qを2連打したときのみアプリが閉じるようにする" [
      # 2 回目: 直前に押されていれば本当に ⌘Q を送る
      (basic {
        from = cmdQ;
        to = [ (key "q" [ "command" ]) ];
        conditions = [
          {
            type = "variable_if";
            name = cmdQTapped;
            value = 1;
          }
        ];
      })
      # 1 回目: 押されたことだけ覚えて，少し経ったら忘れる
      (basic {
        from = cmdQ;
        to = [ (setVar cmdQTapped 1) ];
        to_delayed_action = {
          to_if_invoked = [ (setVar cmdQTapped 0) ];
          to_if_canceled = [ (setVar cmdQTapped 0) ];
        };
      })
    ])

    (rule "Left ctrl + hjkl to arrow keys Vim" [
      (vimArrow "h" "left_arrow")
      (vimArrow "j" "down_arrow")
      (vimArrow "k" "up_arrow")
      (vimArrow "l" "right_arrow")
    ])

    (rule "［ US ］左右のコマンドキー（⌘）を、単独で押したときは 英数・かな キー として扱う（左⌘は 英数、右⌘は かな）" [
      (commandAlone "left_command" "japanese_eisuu")
      (commandAlone "right_command" "japanese_kana")
    ])
  ];

  settings = {
    global.show_in_menu_bar = false;
    profiles = [
      {
        name = "Default profile";
        selected = true;
        simple_modifications = [
          {
            from.key_code = "caps_lock";
            to = [ { key_code = "left_control"; } ];
          }
        ];
        complex_modifications.rules = rules;
        virtual_hid_keyboard.keyboard_type_v2 = "ansi";
      }
    ];
  };
in
{
  xdg.configFile."karabiner/karabiner.json" = {
    text = builtins.toJSON settings;
    # GUI が実ファイルに置き換えていても上書きする
    force = true;
  };
}
