#!/usr/bin/env python3
"""cornix.vil から、使っているレイヤーのキーマップ図を keymap.svg に描く．

.vil を Vial で保存し直したら `python3 keyboards/cornix/render.py` で描き直す．
標準ライブラリだけで動く．
"""

import json
import re
from html import escape
from pathlib import Path

HERE = Path(__file__).parent
VIL = HERE / "cornix.vil"
OUT = HERE / "keymap.svg"

ROWS = 4  # 片手あたりの行数．.vil の layout は左手 4 行 → 右手 4 行の順
COLS = 6  # 片手あたりのキー列．7 列目はエンコーダーの押し込み
KEY = 56  # キー 1 個の一辺 (px)
GAP = 4
HALF_GAP = 160  # 左右の間（エンコーダーを置く）
PAD = 24
TITLE_H = 28

NAMES = {
    "TRNS": "▽", "NO": "", "SPACE": "Space", "ENTER": "Enter", "BSPACE": "BS",
    "TAB": "Tab", "ESCAPE": "Esc", "LCTRL": "Ctrl", "RCTRL": "Ctrl",
    "LSHIFT": "Shift", "RSHIFT": "Shift", "LALT": "Opt", "RALT": "Opt",
    "LGUI": "Cmd", "RGUI": "Cmd", "LANG1": "かな", "LANG2": "英数",
    "MINUS": "-", "EQUAL": "=", "LBRACKET": "[", "RBRACKET": "]",
    "BSLASH": "\\", "SCOLON": ";", "QUOTE": "'", "GRAVE": "`",
    "COMMA": ",", "DOT": ".", "SLASH": "/",
    "LEFT": "←", "RIGHT": "→", "UP": "↑", "DOWN": "↓",
    "MUTE": "Mute", "VOLU": "Vol+", "VOLD": "Vol-",
    "BTN1": "Click", "BTN2": "RClick", "BTN3": "MClick",
    "MS_L": "M←", "MS_R": "M→", "MS_U": "M↑", "MS_D": "M↓",
    "WH_U": "Wh↑", "WH_D": "Wh↓",
}
SHIFTED = {
    "1": "!", "2": "@", "3": "#", "4": "$", "5": "%", "6": "^", "7": "&",
    "8": "*", "9": "(", "0": ")", "LBRACKET": "{", "RBRACKET": "}",
    "MINUS": "_", "EQUAL": "+", "QUOTE": '"', "SCOLON": ":", "SLASH": "?",
    "GRAVE": "~", "BSLASH": "|", "COMMA": "<", "DOT": ">",
}


def basic(code: str) -> str:
    name = code.removeprefix("KC_")
    return NAMES.get(name, name)


def label(code) -> tuple[str, str]:
    """(メイン表記, 下に小さく出す補足) を返す．"""
    if code == -1:
        return "", ""
    if m := re.fullmatch(r"LSFT\(KC_(\w+)\)", code):
        return SHIFTED.get(m[1], "⇧" + basic("KC_" + m[1])), ""
    if m := re.fullmatch(r"LT(\d+)\((\w+)\)", code):
        return basic(m[2]), f"hold L{m[1]}"
    if m := re.fullmatch(r"(MO|TG|TO|OSL)\((\d+)\)", code):
        return f"L{m[2]}", m[1]
    if m := re.fullmatch(r"TD\((\d+)\)", code):
        return f"TD{m[1]}", "tap dance"
    return basic(code), ""


def used_layers(layout) -> list[int]:
    """エンコーダーの押し込み以外に何か割り当ててあるレイヤー．"""
    used = []
    for i, layer in enumerate(layout):
        keys = [k for row in layer for k in row[:COLS]]
        if i == 0 or any(k not in ("KC_NO", "KC_TRNS", -1) for k in keys):
            used.append(i)
    return used


def key_rect(x, y, code, cls="key") -> str:
    main, sub = label(code)
    kind = {"▽": " trns", "": " none"}.get(main, "")
    out = [f'<rect class="{cls}{kind}" x="{x}" y="{y}" width="{KEY}" height="{KEY}" rx="8"/>']
    cy = y + KEY / 2 + (-4 if sub else 5)
    size = 15 if len(main) <= 3 else 11
    out.append(f'<text x="{x + KEY / 2}" y="{cy}" font-size="{size}">{escape(main)}</text>')
    if sub:
        out.append(f'<text class="sub" x="{x + KEY / 2}" y="{y + KEY - 9}">{escape(sub)}</text>')
    return "".join(out)


def knob(cx, cy, press, turn) -> str:
    ccw, cw = (label(t)[0] for t in turn)
    r = KEY / 2
    return (
        f'<circle class="knob" cx="{cx}" cy="{cy}" r="{r}"/>'
        f'<text x="{cx}" y="{cy + 5}" font-size="12">{escape(label(press)[0])}</text>'
        f'<text class="sub" x="{cx}" y="{cy + r + 16}">{escape(ccw)} / {escape(cw)}</text>'
    )


def draw_layer(idx, layer, encoders, top) -> str:
    step = KEY + GAP
    half_w = COLS * step - GAP
    right_x = PAD + half_w + HALF_GAP
    parts = [f'<text class="title" x="{PAD}" y="{top + 18}">Layer {idx}</text>']
    top += TITLE_H
    for r in range(ROWS):
        left, right = layer[r], layer[ROWS + r]
        y = top + r * step
        for c in range(COLS):
            parts.append(key_rect(PAD + c * step, y, left[c]))
            # 右手は外側（小指側）から並んでいるので左右反転して描く
            parts.append(key_rect(right_x + (COLS - 1 - c) * step, y, right[c]))
        cx_l, cx_r = PAD + half_w + HALF_GAP * 0.27, right_x - HALF_GAP * 0.27
        if left[COLS] != -1:
            parts.append(knob(cx_l, y + KEY / 2, left[COLS], encoders[0]))
        if right[COLS] != -1:
            parts.append(knob(cx_r, y + KEY / 2, right[COLS], encoders[1]))
    return "".join(parts)


def main() -> None:
    vil = json.loads(VIL.read_text())
    layers = used_layers(vil["layout"])
    step = KEY + GAP
    width = PAD * 2 + 2 * (COLS * step - GAP) + HALF_GAP
    block = TITLE_H + ROWS * step + PAD
    height = PAD + block * len(layers)
    body = "".join(
        draw_layer(i, vil["layout"][i], vil["encoder_layout"][i], PAD + n * block)
        for n, i in enumerate(layers)
    )
    style = """
    svg { font-family: -apple-system, 'Hiragino Sans', sans-serif; }
    .bg { fill: #1e1e2e; }
    .key { fill: #313244; stroke: #45475a; }
    .key.trns { fill: #26263a; }
    .key.none { fill: #1e1e2e; stroke-dasharray: 3 3; }
    .knob { fill: #45475a; stroke: #89b4fa; stroke-width: 2; }
    text { fill: #cdd6f4; text-anchor: middle; }
    .key.trns + text { fill: #6c7086; }
    .sub { font-size: 9px; fill: #a6adc8; }
    .title { font-size: 15px; font-weight: bold; text-anchor: start; fill: #89b4fa; }
    """
    OUT.write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}"><style>{style}</style>'
        f'<rect class="bg" width="100%" height="100%" rx="12"/>{body}</svg>\n'
    )
    print(f"wrote {OUT.relative_to(Path.cwd()) if OUT.is_relative_to(Path.cwd()) else OUT} (layers {layers})")


if __name__ == "__main__":
    main()
