# 入力ソース（Unicode 16 進数入力と azooKey）を switch のたびに有効化し直す
#
# brew bundle が azooKey の pkg を入れ直すと，pkg は IME を root にしか登録しないので，
# ユーザーの「入力ソース」から azooKey が消え，Unicode Hex Input だけが残る．
# defaults で AppleEnabledInputSources を書いても TIS は読み直さないので，
# Carbon の TIS API を JXA から叩いて登録・有効化する．
{ config, pkgs, ... }:
let
  user = config.system.primaryUser;

  azooKeyApp = "/Library/Input Methods/azooKeyMac.app";
  inputSourceIds = [
    "com.apple.keylayout.UnicodeHexInput"
    "dev.ensan.inputmethod.azooKeyMac.Japanese"
  ];
  # azooKey の英数モード (….Roman) は入れない．英字は Unicode 16 進数入力で打つ．
  # TISDisableInputSource は英数モードに対して成功を返すが実際には外れないので，無効化はしない

  enableScript = pkgs.writeText "enable-input-sources.js" ''
    ObjC.import('Carbon');
    ObjC.bindFunction('TISRegisterInputSource', ['int', ['id']]);
    ObjC.bindFunction('TISCreateInputSourceList', ['id', ['id', 'bool']]);
    ObjC.bindFunction('TISEnableInputSource', ['int', ['id']]);

    function run(argv) {
      const [appPath, ...ids] = argv;
      if ($.NSFileManager.defaultManager.fileExistsAtPath(appPath)) {
        $.TISRegisterInputSource($.NSURL.fileURLWithPath(appPath));
      }
      const missing = [];
      for (const id of ids) {
        const filter = $.NSDictionary.dictionaryWithObjectForKey($(id), $('TISPropertyInputSourceID'));
        const list = $.TISCreateInputSourceList(filter, true);
        if (list.count === 0) missing.push(id);
        for (let i = 0; i < list.count; i++) $.TISEnableInputSource(list.objectAtIndex(i));
      }
      return missing.length ? 'input source not found: ' + missing.join(', ') : "";
    }
  '';
in
{
  # postActivation は homebrew の後に走る．root で動くので，ログイン中のユーザーのセッションで実行する
  system.activationScripts.postActivation.text = ''
    echo "enabling input sources..." >&2
    uid=$(id -u ${user})
    launchctl asuser "$uid" sudo -u ${user} \
      /usr/bin/osascript -l JavaScript ${enableScript} \
      ${pkgs.lib.escapeShellArgs ([ azooKeyApp ] ++ inputSourceIds)} >&2 || true
  '';
}
