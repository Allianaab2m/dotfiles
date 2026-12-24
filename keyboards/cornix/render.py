#!/usr/bin/env python3
"""cornix.vil のキーマップを、Cornix の実際のキー配置の上に描いて keymap.svg にする．

キーの位置は layout.json（キーボードのファームウェアが Vial に渡す定義．KLE 形式）から取る．
.vil を Vial で保存し直したら `python3 keyboards/cornix/render.py` で描き直す．
標準ライブラリだけで動く．
"""

import json
import math
import re
from html import escape
from pathlib import Path

HERE = Path(__file__).parent
VIL = HERE / "cornix.vil"
LAYOUT = HERE / "layout.json"
OUT = HERE / "keymap.svg"

U = 58  # 1 キー分 (px)
GAP = 5
PAD = 28
TITLE_H = 30
ENCODER_COL = 6  # マトリクスの 7 列目はエンコーダーの押し込み

NAMES = {
    "TRNS": "▽", "NO": "", "SPACE": "Space", "ENTER": "Enter", "BSPACE": "BS",
    "TAB": "Tab", "ESCAPE": "Esc", "LCTRL": "Ctrl", "RCTRL": "Ctrl",
    "LSHIFT": "Shift", "RSHIFT": "Shift", "LALT": "Opt", "RALT": "Opt",
    "LGUI": "Cmd", "RGUI": "Cmd", "LANG1": "かな", "LANG2": "英数",
    "MINUS": "-", "EQUAL": "=", "LBRACKET": "[", "RBRACKET": "]",
    "BSLASH": "\\", "SCOLON": ";", "QUOTE": "'", "GRAVE": "`",
    "COMMA": ",", "DOT": ".", "SLASH": "/",
    "LEFT": "←", "RIGHT": "→", "UP": "↑", "DOWN": "↓",
    "HOME": "Home", "END": "End", "PGUP": "PgUp", "PGDOWN": "PgDn",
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
MOD_SYMBOLS = {"LCTL": "⌃", "LALT": "⌥", "LGUI": "⌘", "LSA": "⌥⇧", "LCA": "⌃⌥",
               "MEH": "⌃⌥⇧", "HYPR": "✦", "LAG": "⌥⌘", "LSG": "⇧⌘"}


def basic(code: str) -> str:
    name = code.removeprefix("KC_")
    return NAMES.get(name, name)


def label(code, custom) -> tuple[str, str]:
    """(メイン表記, 下に小さく出す補足) を返す．"""
    if code == -1:
        return "", ""
    if m := re.fullmatch(r"USER(\d+)", code):
        n = int(m[1])
        return (custom[n]["shortName"].replace("\n", " "), "") if n < len(custom) else (code, "")
    if m := re.fullmatch(r"LSFT\(KC_(\w+)\)", code):
        return SHIFTED.get(m[1], "⇧" + basic("KC_" + m[1])), ""
    if m := re.fullmatch(r"(\w+)\((KC_\w+)\)", code):
        if m[1] in MOD_SYMBOLS:
            return MOD_SYMBOLS[m[1]] + basic(m[2]), ""
    if m := re.fullmatch(r"[LR](CTL|SFT|ALT|GUI)_T\((\w+)\)", code):
        return basic(m[2]), "hold " + {"CTL": "Ctrl", "SFT": "Shift", "ALT": "Opt", "GUI": "Cmd"}[m[1]]
    if m := re.fullmatch(r"LT(\d+)\((\w+)\)", code):
        return basic(m[2]), f"hold L{m[1]}"
    if m := re.fullmatch(r"(MO|TG|TO|OSL)\((\d+)\)", code):
        return f"L{m[2]}", m[1]
    if m := re.fullmatch(r"TD\((\d+)\)", code):
        return f"TD{m[1]}", "tap dance"
    return basic(code), ""


def parse_kle(rows) -> list[dict]:
    """KLE の行リストを {row, col, x, y, w, h, r, rx, ry}（単位はキー 1 個分）に展開する．

    kle-serial と同じ規則：rx / ry を指定するとそこが新しい原点になり，
    行が変わると x はその原点に戻り，y は 1 進む．
    """
    keys = []
    cur = dict(x=0.0, y=0.0, w=1.0, h=1.0, r=0.0, rx=0.0, ry=0.0)
    cluster = [0.0, 0.0]
    for row in rows:
        for item in row:
            if isinstance(item, dict):
                if "r" in item:
                    cur["r"] = item["r"]
                if "rx" in item:
                    cur["rx"] = cluster[0] = item["rx"]
                    cur["x"], cur["y"] = cluster
                if "ry" in item:
                    cur["ry"] = cluster[1] = item["ry"]
                    cur["x"], cur["y"] = cluster
                cur["x"] += item.get("x", 0)
                cur["y"] += item.get("y", 0)
                cur["w"], cur["h"] = item.get("w", 1), item.get("h", 1)
                continue
            parts = item.split("\n")
            # 10 番目のラベルが "e" のものはエンコーダーの回転．位置は盤面の外なので描かない
            if not (len(parts) > 9 and parts[9] == "e"):
                r, c = map(int, parts[0].split(","))
                keys.append(dict(cur, row=r, col=c))
            cur["x"] += cur["w"]
            cur["w"] = cur["h"] = 1.0
        cur["y"] += 1
        cur["x"] = cur["rx"]
    return keys


def corners(k):
    """回転を適用したキーの四隅（単位はキー 1 個分）．"""
    t = math.radians(k["r"])
    for dx, dy in ((0, 0), (k["w"], 0), (0, k["h"]), (k["w"], k["h"])):
        px, py = k["x"] + dx - k["rx"], k["y"] + dy - k["ry"]
        yield (k["rx"] + px * math.cos(t) - py * math.sin(t),
               k["ry"] + px * math.sin(t) + py * math.cos(t))


def draw_key(k, code, custom, ox, oy) -> str:
    x, y = ox + k["x"] * U + GAP / 2, oy + k["y"] * U + GAP / 2
    w, h = k["w"] * U - GAP, k["h"] * U - GAP
    main, sub = label(code, custom)
    kind = {"▽": " trns", "": " none"}.get(main, "")
    lines = main.split(" ") if len(main) > 6 and " " in main else [main]
    size = 15 if len(main) <= 3 else 12 if len(main) <= 5 else 10
    cx, cy = x + w / 2, y + h / 2 + (-4 if sub else 5) - (len(lines) - 1) * 6
    out = [f'<rect class="key{kind}" x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="8"/>']
    for i, line in enumerate(lines):
        out.append(f'<text x="{cx:.1f}" y="{cy + i * 12:.1f}" font-size="{size}">{escape(line)}</text>')
    if sub:
        out.append(f'<text class="sub" x="{cx:.1f}" y="{y + h - 8:.1f}">{escape(sub)}</text>')
    body = "".join(out)
    if k["r"]:
        rx, ry = ox + k["rx"] * U, oy + k["ry"] * U
        return f'<g transform="rotate({k["r"]} {rx:.1f} {ry:.1f})">{body}</g>'
    return body


def draw_knob(k, press, turn, custom, ox, oy) -> str:
    ccw, cw = (label(t, custom)[0] for t in turn)
    cx, cy = ox + (k["x"] + 0.5) * U, oy + (k["y"] + 0.5) * U
    r = U * 0.5
    return (
        f'<circle class="knob" cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}"/>'
        f'<text x="{cx:.1f}" y="{cy + 5:.1f}" font-size="12">{escape(label(press, custom)[0])}</text>'
        f'<text class="sub" x="{cx:.1f}" y="{cy + r + 14:.1f}">{escape(ccw)} / {escape(cw)}</text>'
    )


def used_layers(layout) -> list[int]:
    """エンコーダーの押し込み以外に何か割り当ててあるレイヤー．"""
    used = []
    for i, layer in enumerate(layout):
        keys = [k for row in layer for k in row[:ENCODER_COL]]
        if i == 0 or any(k not in ("KC_NO", "KC_TRNS", -1) for k in keys):
            used.append(i)
    return used


def main() -> None:
    vil = json.loads(VIL.read_text())
    definition = json.loads(LAYOUT.read_text())
    custom = definition.get("customKeycodes", [])
    keys = parse_kle(definition["layouts"]["keymap"])

    pts = [p for k in keys for p in corners(k)]
    min_x, min_y = min(p[0] for p in pts), min(p[1] for p in pts)
    board_w = (max(p[0] for p in pts) - min_x) * U
    board_h = (max(p[1] for p in pts) - min_y) * U + 18  # ノブの下の回転表記ぶん
    layers = used_layers(vil["layout"])
    block = TITLE_H + board_h + PAD
    width, height = board_w + PAD * 2, PAD + block * len(layers)

    parts = []
    for n, i in enumerate(layers):
        top = PAD + n * block
        parts.append(f'<text class="title" x="{PAD}" y="{top + 18}">Layer {i}</text>')
        ox, oy = PAD - min_x * U, top + TITLE_H - min_y * U
        layer, encoders = vil["layout"][i], vil["encoder_layout"][i]
        for k in keys:
            code = layer[k["row"]][k["col"]]
            if k["col"] == ENCODER_COL:
                side = 0 if k["row"] < len(layer) // 2 else 1
                parts.append(draw_knob(k, code, encoders[side], custom, ox, oy))
            else:
                parts.append(draw_key(k, code, custom, ox, oy))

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
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width:.0f}" height="{height:.0f}" '
        f'viewBox="0 0 {width:.0f} {height:.0f}"><style>{style}</style>'
        f'<rect class="bg" width="100%" height="100%" rx="12"/>{"".join(parts)}</svg>\n'
    )
    print(f"wrote {OUT.name} (layers {layers})")


if __name__ == "__main__":
    main()
