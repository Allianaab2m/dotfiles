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

- 親指の `英数` は、押しっぱなしで Layer 1（数字・記号・矢印）になる
- 親指の `かな` は、押しっぱなしで ⌥ になる。OmniWM の操作はすべて ⌥ のショートカットで、割り当ては `config/omniwm/settings.luau` で決める
- `英数` と `かな` を同時に押すと Layer 2（Bluetooth・メディア）になる
- 左のノブは音量（押すと Mute），右のノブはスクロール（押すと中クリック）。Layer 1 では左がワークスペースの前後、右が窓の縮小・拡大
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
