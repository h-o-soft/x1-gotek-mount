# SHARP X1 5インチFDDベイ用 Gotek マウンタ

![組立プレビュー](img/preview.png)

SHARP X1 の5インチ(5.25")FDDベイに、3.5インチサイズの **Gotek フロッピーエミュレータ** を固定する、3Dプリント用の**パラメトリック**なアダプタです。

Gotek は5インチベイには小さすぎてスカスカで固定できません。このマウンタが隙間を埋めて正しい位置に保持します。**元ドライブの側面ネジ位置を踏襲**しているので、ベイにそのまま留まります。前面は2段構成のベゼルで隙間を隠し、Gotek 前面（OLED／ボタン／USB）を四角い開口から出します。

**OpenSCAD** で設計しているので、`src/params.scad` を編集すれば各自の Gotek／X1 の実測に合わせられます（全寸法がここに集約されています）。

## パーツ

| パート | 内容 |
|---|---|
| `mount` | 本体。Gotek を背面から入れて M3 ネジで固定。 |
| `bezel` | 前面パネル。ピンで本体にハメ込む。寝かせて印刷すれば開口にサポート不要。 |
| `calibration` | ネジ穴のはめ合い確認用の小片（本体を刷る前に）。 |
| `half` | 左半分の切り出し。全部刷らずにネジ穴位置を確認する用。 |

印刷済み STL は `dist/`（`mount.stl` / `bezel.stl`）にあります。

## ソースからのビルド

[OpenSCAD](https://openscad.org/) が必要です。PATH に無ければ `make OPENSCAD=/path/to/openscad` で指定してください。

```sh
make             # mount（本体）    -> build/mount.stl
make bezel       # 前面パネル        -> build/bezel.stl
make calibration # ネジ穴 校正片
make half        # 左半分の確認用
```

## ネジ・印刷

- **M3 ネジ**（ベイ固定・Gotek 保持とも）。
- 本体は底面を下にして印刷。ベゼルは寝かせて（開口が上を向く向き）印刷するとサポート不要です。

## 注意

寸法は1台の X1／Gotek 個体での実測値です。Gotek の基板リビジョンや X1 の機種差があるので、**手持ちのハードでネジ穴位置を確認**し、必要なら `src/params.scad` を調整してください。

## ライセンス

[CC BY 4.0](LICENSE) — クレジット表示すれば、改変・再配布・商用利用も自由です。

---

English: see [README.en.md](README.en.md)
