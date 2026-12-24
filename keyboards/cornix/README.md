# Cornix

![Cornix](./images/cornix.jpg)

## Spec

| | |
| -- | -- |
| Keyboard | Cornix |
| Switches | TODO |
| Keycaps | TODO |
| Firmware | Vial |

## Keymap

![keymap](./keymap.svg)

- 親指の `英数` / `かな` は、押しっぱなしでそれぞれ Layer 1 / Layer 2 になる
- `英数` と `かな` を同時に押すと Layer 3（マウス操作）になる
- 左のノブは音量（押すと Mute），右のノブはスクロール（押すと中クリック）
- `▽` は下のレイヤーのキーをそのまま使う（透過）

## Files

- `cornix.vil` — Vial の書き出し。Vial の Load / Save でこのファイルを直接開く・上書きする
- `layout.json` — キーの物理配置（Vial がキーボードから読み出す定義。ファームウェア V1.12）。図はこの上に描く
- `keymap.svg` — `cornix.vil` と `layout.json` から生成した図。手で編集しない
- `render.py` — 図を描き直すスクリプト

`cornix.vil` を保存し直したら、図も描き直す。

```sh
python3 keyboards/cornix/render.py
```
