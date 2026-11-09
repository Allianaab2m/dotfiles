# PlemolJP35 Console NF に emela のロゴを足したもの．
# 元の plemoljp-nf を丸ごと置き換えるので，他のファミリーもそのまま入っている．
{
  plemoljp-nf,
  fontforge,
  runCommand,
}:
let
  # Nerd Fonts が使わない Supplementary PUA-B の先頭
  codepoint = "100000";
in
runCommand "plemoljp-nf-emela-${plemoljp-nf.version}"
  {
    nativeBuildInputs = [ (fontforge.override { withPython = true; }) ];
    passthru = { inherit codepoint; };
  }
  ''
    cp -r --no-preserve=mode ${plemoljp-nf} $out
    fontforge -script ${./patch.py} ${./emela.svg} ${codepoint} \
      $out/share/fonts/truetype/PlemolJP35ConsoleNF-*.ttf
  ''
