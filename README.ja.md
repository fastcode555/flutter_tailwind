# flutter_tailwind

[English](README.md) | [简体中文](README.zh-CN.md) | **日本語** | [한국어](README.ko.md) | [Deutsch](README.de.md) | [Français](README.fr.md)

[![pub package](https://img.shields.io/pub/v/flutter_tailwind.svg)](https://pub.dev/packages/flutter_tailwind)
[![license](https://img.shields.io/github/license/fastcode555/flutter_tailwind)](LICENSE)
[![CI](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml/badge.svg)](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml)

**Flutter 向けの Tailwind CSS 風チェーン型ユーティリティ。** ウィジェットのスタイルを、ネストしたコンストラクタではなく短いトークンのチェーンで記述します。

```dart
'Hello'.text.f16.bold.red.mk
container.s100.white.rounded12.shadowMd.child(child)
row.p16.spacing12.children([a, b, c])
```

すべてのチェーンは、手で書いた場合と同じ通常の Flutter ウィジェット（`Container`、`Text`、`Row`、`DecoratedBox` など）にコンパイルされます。コード生成も、実行時の魔法も、新しく覚えるウィジェットツリーもありません。

---

## 目次

- [ネイティブ vs flutter_tailwind](#ネイティブ-vs-flutter_tailwind)
- [インストール](#インストール)
- [クイックスタート](#クイックスタート)
- [チェーンの仕組み](#チェーンの仕組み)
- [トークン早見表](#トークン早見表)
- [画面サイズ適応（オプション）](#画面サイズ適応オプション)
- [テーマのプライマリカラー（オプション）](#テーマのプライマリカラーオプション)
- [ウィジェットギャラリー](#ウィジェットギャラリー)
- [デモアプリ](#デモアプリ)
- [その他のドキュメント](#その他のドキュメント)

---

## ネイティブ vs flutter_tailwind

以下の各画像は、同じ UI を 2 通りの方法で書いたものです。左が素の Flutter、右が `flutter_tailwind` で、それぞれの**実際のレンダリング結果**も示しています。

これらの画像はモックアップではありません。ウィジェットテスト（[`test/readme_compare/`](test/readme_compare/)）によって生成されており、両方のバージョンをレンダリングして**ピクセル単位で完全に一致することを検証**したうえで、実際に実行したコードをそのまま画像に書き出しています。`tool/gen_readme_compare.sh` で再生成できます。

| # | シナリオ | ネイティブ（行数 / 文字数） | flutter_tailwind（行数 / 文字数） | 削減された文字数 |
|---|---|---|---|---|
| 1 | テキストスタイル | 30 / 407 | 5 / 180 | **56%** |
| 2 | カードコンテナ | 27 / 426 | 3 / 111 | **74%** |
| 3 | リストタイル | 43 / 643 | 9 / 277 | **57%** |
| 4 | タグチップ | 18 / 283 | 5 / 125 | **56%** |
| 5 | グラデーションボタン | 43 / 661 | 7 / 237 | **64%** |
| 6 | 実践例：注文カード | 118 / 1775 | 23 / 651 | **63%** |

### 1. テキストスタイル

フォントサイズ、ウェイト、色、装飾はトークンになります：`.f24.bold.indigo`、`.lineThrough`。`column` には `SizedBox` のスペーサーの代わりに `.spacing8` を指定します。

![テキストスタイル：ネイティブ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/01_text.png)

### 2. カードコンテナ

パディング、角丸、ボーダー、シャドウを 1 行で指定できます。`shadowMd` は Tailwind の `shadow-md`（2 層の `BoxShadow`）に対応するプリセットです。

![カードコンテナ：ネイティブ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/02_card.png)

### 3. リストタイル

`row` / `column` は色、パディング、間隔を直接受け付けます。ラップ用の `Container` も、子要素間の `SizedBox` も不要で、`.expanded` が `Expanded(child: …)` ラッパーの代わりになります。

![リストタイル：ネイティブ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/03_list_tile.png)

### 4. タグチップ

`wrap.spacing8.runSpacing8` と、タグごとのピル型 `container` で構成します。

![タグチップ：ネイティブ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/04_tags.png)

### 5. グラデーションボタン

どのウィジェットも `.click(onTap: …)` で終えることができ、（デバウンス付きの）`GestureDetector` でラップされます。グラデーションのようにプリセットトークンがないものは、通常のメソッド `.gradient(...)` にフォールバックします。

![グラデーションボタン：ネイティブ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/05_button.png)

### 6. 実践例：注文カード

ここまでのすべてを組み合わせた完全なコンポーネントです。スタイル指定が構造を覆い隠さなくなるため、UI の構造がひと目で読み取れます。

![注文カード：ネイティブ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/06_order_card.png)

---

## インストール

```yaml
dependencies:
  flutter_tailwind: ^2.2.0
```

```bash
flutter pub get
```

```dart
import 'package:flutter_tailwind/flutter_tailwind.dart';
```

このパッケージは `cached_network_image` と `flutter_staggered_grid_view` を再エクスポートしているため、これらに個別に依存する必要はありません。

## クイックスタート

初期化は不要です。インポートしてそのまま使えます。

```dart
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: column.center.spacing16.children([
        'Hello, flutter_tailwind'.text.f24.bold.indigo.mk,
        container.s100.rounded16.amber.shadowLg.mk,
        'Tap me'.elevatedButton.blue.textWhite.click(onTap: () {}),
      ]),
    );
  }
}
```

## チェーンの仕組み

```
<entry> . <style tokens…> . <terminator>
```

- **エントリ**はチェーンの起点です。トップレベルの getter（`container`、`row`、`column`、`stack`、`wrap`、`listview`、`gridview` など）または拡張（`'text'.text`、`'url'.image`、`'path'.asset`、`Icons.add.icon`、`'Label'.elevatedButton` など）を使います。
- **スタイルトークン**は `.red`、`.f16`、`.p16`、`.rounded8` のような定義済みの getter です。順序は問いません。
- **ターミネーター**がウィジェットを生成します。エントリに応じて選択してください。

| エントリ | ターミネーター |
|---|---|
| `container`, `sizedBox` | `.mk`（子なし）または `.child(widget)` |
| `'s'.text`, `'url'.image`, `.asset`, `.icon`, `.svg` | `.mk` |
| `row`, `column`, `stack`, `wrap` | `.children([...])` — `.mk` は使用不可 |
| `'s'.elevatedButton` / `textButton` / `outlinedButton` | `.click(onTap: ...)` |
| `checkBox` | `.onChanged(value, (v) {})` |
| `radio` | `.onChanged(value, groupValue, (v) {})` |
| `listview`, `gridview` | `.builder(count, (ctx, i) => w)` または `.dataBuilder<T>(list, (ctx, i, item) => w)` |
| `ts` / `bd` | `.mk` → `TextStyle` / `BoxDecoration` の値を返す |

`.mk` は **"make"（生成する）** の意味です。さらに、どのウィジェットも `.click(onTap:)`、`.inkWellClick(onTap:)`、`.iconClick(onTap:)` でラップできます。`.click` は既定で、直前のタップから 500 ms 以内のタップを無視します（アプリ全体で共通）。二重送信の防止用です。素早く連続してタップする UI では `debounce: false` を渡してください。

## トークン早見表

プリセットがない値には、メソッド形式を使います：`.w(123)`、`.p(13)`、`.rounded(5)`、`.f(17.5)`、`.color(myColor)`。

| 軸 | トークン | プリセット値 |
|---|---|---|
| サイズ | `wN` `hN` `sN`（正方形） | 1–20、22–98 の偶数、55/65/75/85/95、100–400 を 5 刻み |
| 画面サイズ | `wFull` `hFull` `wFull50` … | 5 刻みのパーセンテージ（`Tailwind.instance.init` が必要） |
| パディング | `p` `pl` `pr` `pt` `pb` `ph` `pv` + N | 0–100 の偶数 |
| マージン | `m` `ml` `mr` `mt` `mb` `mh` `mv` + N | 2–100 の偶数 |
| 角丸 | `roundedN`、`roundedTl/Tr/Bl/Br/T/B/L/R` + N、`circle` | 1–10、12–50 の偶数 |
| ボーダー幅 | `borderN`、`borderT/R/B/L` + N、`borderDashed` | 0–10、12–50 の偶数 |
| フォントサイズ | `fN` | 5–40、42–60 の偶数、65–100 を 5 刻み |
| フォントウェイト | `thin` `light` `normal` `medium` `semibold` `bold` `extrabold` · `w100`…`w900` | |
| テキスト | `italic` `underline` `lineThrough` `maxLine1`…`maxLine9` `center` `left` `right` | |
| 間隔 | `spacingN` `runSpacingN` | 2–32 の偶数 |
| 色（塗りつぶし） | `red` `blue100` `grey600` `redAccent` `black54` `white70` … | すべての Material カラーと濃淡 |
| 文字色 | `textRed` `textWhite` … | |
| ボーダー色 | `borderRed` `borderGrey200` … | |
| シャドウ | `cardShadow` `shadowSm` `shadowMd` `shadowLg` `shadowXl` | Tailwind のシャドウスケール |
| 不透明度 | `opacity5` … `opacity95` | 5 刻み |
| レイアウト | `expanded` `center` `spaceBetween` `spaceEvenly` `crossStart` `crossEnd` `min` | |
| 画像のフィット | `cover` `contain` `fill` `fitWidth` `fitHeight` | |

検証済みの完全なトークン一覧は [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md) にあります。

## 画面サイズ適応（オプション）

デフォルトではスケーリングは行われません。`container.w200.mk` はどの環境でも 200 論理ピクセルです。スケーリングしたい場合は、お好みのライブラリを使って 4 つのメソッドを持つ `SizeAdapter` を実装し、一度だけ登録します。

```dart
class ScreenUtilSizeAdapter implements SizeAdapter {
  const ScreenUtilSizeAdapter();
  @override double w(double v) => v.w;   // width
  @override double h(double v) => v.h;   // height
  @override double r(double v) => v.r;   // radius / padding / shadow
  @override double sp(double v) => v.sp; // font size
}

void main() {
  Tailwind.instance.configSizeAdapter(const ScreenUtilSizeAdapter());
  runApp(const MyApp());
}
```

詳しくは [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md) を参照してください。

## テーマのプライマリカラー（オプション）

`.primary` / `.textPrimary` / `.borderPrimary` をテーマに連動させ、`wFull` / `hFull` 系を有効にするには、`MaterialApp` の内側から `init` を呼び出します。

```dart
MaterialApp(
  theme: ThemeData(primaryColor: Colors.blue),
  builder: (context, child) {
    Tailwind.instance.init(context);
    return child!;
  },
  home: const HomePage(),
);
```

## ウィジェットギャラリー

### テキスト

![テキスト](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/text_image.png)

```dart
'Hello world'.text.lightGreen.f30.bold.lineThrough.mk
'Price'.text.f14.grey600.maxLine1.mk
```

### アイコン、SVG、画像

![アイコンと画像](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_and_icon_image.png)

```dart
Icons.connected_tv_sharp.icon.redAccent.s100.mk
R.icAirPlay.svg.black.s100.mk
R.icDefPlaylist.asset.border2.borderLightGreen.rounded16.s100.mk
R.icDefPlaylist.asset.s100.circle.border2.borderLightGreen.mk
```

### ネットワーク画像

![ネットワーク画像](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/url_image.png)

```dart
url.image.s100.mk
url.image.rounded12.s100.mk
url.image.border5.borderBrown.circle.s100.mk
// custom loading / error widgets instead of the default shimmer
url.image.rounded12.s100.placeBuilder((_, __) => loading).errorBuilder((_, __, ___) => broken).mk
```

### コンテナ

![コンテナ](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/container_image.png)

```dart
container.s100.circle.orangeAccent.borderBrown.cardShadow.border5.mk
container.s100.circle.amberAccent.borderBrown.cardShadow.center.border5.child(const Text("I'm hero"))
```

### ボタン

![ボタン](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/button_image.png)

```dart
'Text Button'.textButton.textWhite.redAccent.borderGreen.click(onTap: () {})
'Text Button'.textButton.yellow.icon(Icons.ac_unit).rounded8.borderGreen.click(onTap: () {})
'Elevated Button'.elevatedButton.blue.textWhite.click(onTap: () {})
'Outline Button'.outlinedButton.icon(Icons.ac_unit).borderRed.border2.click(onTap: () {})
iconButton.icon(Icons.ac_unit).green.click(onTap: () {})
Icons.ac_unit.icon.redAccent.iconClick(onTap: () {})
```

### CheckBox と Radio

![CheckBox](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/check_box_image.png)

```dart
checkBox.blue.borderBlack.shadowMd.material.s50.onChanged(false, onChanged)
checkBox.circle.orange.icon(Icons.edit).borderBlack.justIcon.onChanged(true, onChanged)
checkBox.green.borderRed.enableBorder.onChanged(false, onChanged)
```

![Radio](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/radio_image.png)

```dart
radio.circle.material.onChanged(0, groupValue, onChanged)
radio.enableBorder.orange.borderBlack.onChanged(1, groupValue, onChanged)
radio.circle.justIcon.red.icon(Icons.edit).onChanged(2, groupValue, onChanged)
```

### ListView

![ListView](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_2.png)

```dart
listview.neverScroll.shrinkWrap.horizontal.h50.builder(10, itemBuilder)
listview.divider.pl16.pr16.neverScroll.shrinkWrap.builder(3, itemBuilder)
listview.separated16.p16.dataBuilder<Post>(posts, (_, index, post) => PostItem(post))

// insert a banner every 3 items
listview.neverScroll.shrinkWrap.divider.step3.builder(
  10,
  (_, i) => 'child: $i'.text.f30.bold.redAccent.mk,
  stepBuilder: (_, i) => container.red.p8.child('banner: $i'.text.bold.f20.white.mk),
)
```

### GridView

![GridView](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_5.png)

```dart
gridview.neverScroll.crossAxisCount3.spacing8.p8.shrinkWrap.builder(
  5,
  (_, __) => url.image.border2.borderRed.circle.s50.mk,
)
```

## デモアプリ

[`example/`](example/) 内のすべてのデモ画面は flutter_tailwind で書かれています（`cd example && flutter run`）。

| Facebook | WeChat | フードデリバリー | 映画 |
|---|---|---|---|
| ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/facebook_01.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/wechat.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_food.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_movie.jpg) |

## その他のドキュメント

- [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md) — 公式の API リファレンス：正確なトークン一覧、エントリ → ターミネーターの対応表、ビルダー → 軸のマトリクス。**AI アシスタントでコードを書く場合は、ここを参照させてください。**
- [`doc/getting-started.md`](doc/getting-started.md) — インストール、最小限の使い方、画面サイズ適応、テーマカラー
- [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md) — `SizeAdapter` の設定
- [`doc/patterns/spacing.md`](doc/patterns/spacing.md) — `spacing*` と手動スペーサーの使い分け
- [`CHANGELOG.md`](CHANGELOG.md) — リリースノートと v1 → v2 の移行ガイド

> このライブラリは `build_runner` を**使用しません**。`lib/src/` 配下の `.g.dart` ファイルは手書きの `part` ファイルです。

## ライセンス

[BSD-3-Clause](LICENSE)
