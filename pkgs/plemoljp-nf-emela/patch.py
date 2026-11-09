# fontforge -script patch.py <svg> <codepoint(hex)> <font.ttf>...
# 既存の Nerd Font アイコン（nf-dev-rust）の外接矩形と送り幅に合わせて SVG を流し込む．
import sys
import fontforge
import psMat

svg, codepoint, fonts = sys.argv[1], int(sys.argv[2], 16), sys.argv[3:]
REFERENCE = 0xE7A8

for path in fonts:
    font = fontforge.open(path)
    ref = font[REFERENCE]
    rx0, ry0, rx1, ry1 = ref.boundingBox()

    glyph = font.createChar(codepoint, "emela")
    glyph.clear()
    glyph.importOutlines(svg)
    # 2色の SVG は単色だと八角形に塗りつぶされる．内側の図形を穴にするため，
    # 入れ子関係から輪郭の向きを揃える
    glyph.correctDirection()

    x0, y0, x1, y1 = glyph.boundingBox()
    scale = min((rx1 - rx0) / (x1 - x0), (ry1 - ry0) / (y1 - y0))
    glyph.transform(psMat.translate(-x0, -y0))
    glyph.transform(psMat.scale(scale))
    w, h = (x1 - x0) * scale, (y1 - y0) * scale
    glyph.transform(psMat.translate((ref.width - w) / 2, ry0 + ((ry1 - ry0) - h) / 2))
    glyph.width = ref.width

    font.generate(path)
    font.close()
