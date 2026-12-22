# flutter_tailwind

[English](README.md) | **简体中文** | [日本語](README.ja.md) | [한국어](README.ko.md) | [Deutsch](README.de.md) | [Français](README.fr.md)

[![pub package](https://img.shields.io/pub/v/flutter_tailwind.svg)](https://pub.dev/packages/flutter_tailwind)
[![license](https://img.shields.io/github/license/fastcode555/flutter_tailwind)](LICENSE)
[![CI](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml/badge.svg)](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml)

**为 Flutter 带来 Tailwind CSS 风格的链式工具类。** 用一串简短的 token 描述 Widget 样式，告别层层嵌套的构造函数：

```dart
'Hello'.text.f16.bold.red.mk
container.s100.white.rounded12.shadowMd.child(child)
row.p16.spacing12.children([a, b, c])
```

每条链最终生成的，都是你本来要手写的普通 Flutter Widget（`Container`、`Text`、`Row`、`DecoratedBox`……）。没有代码生成，没有运行时魔法，也不需要学习一套新的 Widget 树。

---

## 目录

- [原生写法 vs flutter_tailwind](#原生写法-vs-flutter_tailwind)
- [安装](#安装)
- [快速上手](#快速上手)
- [链式调用的结构](#链式调用的结构)
- [Token 速查表](#token-速查表)
- [屏幕适配（可选）](#屏幕适配可选)
- [主题主色（可选）](#主题主色可选)
- [组件示例](#组件示例)
- [Demo 应用](#demo-应用)
- [更多文档](#更多文档)

---

## 原生写法 vs flutter_tailwind

下面每张图都是同一个 UI 的两种写法——左边是原生 Flutter，右边是 `flutter_tailwind`——并附上两者**真实的渲染结果**。

这些图不是设计稿。它们由一个 widget test（[`test/readme_compare/`](test/readme_compare/)）生成：分别渲染两个版本，**校验两者逐像素完全一致**，再把实际运行的代码原样印到图上。执行 `tool/gen_readme_compare.sh` 即可重新生成。

| # | 场景 | 原生（行数 / 字符数） | flutter_tailwind（行数 / 字符数） | 字符减少 |
|---|---|---|---|---|
| 1 | 文本样式 | 30 / 407 | 5 / 180 | **56%** |
| 2 | 卡片容器 | 27 / 426 | 3 / 111 | **74%** |
| 3 | 列表项 | 43 / 643 | 9 / 277 | **57%** |
| 4 | 标签 | 18 / 283 | 5 / 125 | **56%** |
| 5 | 渐变按钮 | 43 / 661 | 7 / 237 | **64%** |
| 6 | 真实场景：订单卡片 | 118 / 1775 | 23 / 651 | **63%** |

### 1. 文本样式

字号、字重、颜色、装饰线都变成 token：`.f24.bold.indigo`、`.lineThrough`。`column` 直接用 `.spacing8`，不用再插 `SizedBox` 占位。

![文本样式：原生 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/01_text.png)

### 2. 卡片容器

内边距、圆角、边框、阴影一行搞定。`shadowMd` 是与 Tailwind `shadow-md` 对齐的预设（两层 `BoxShadow`）。

![卡片容器：原生 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/02_card.png)

### 3. 列表项

`row` / `column` 直接支持颜色、内边距和间距——不用外包 `Container`，子项之间不用插 `SizedBox`，`.expanded` 代替 `Expanded(child: …)` 包裹。

![列表项：原生 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/03_list_tile.png)

### 4. 标签

`wrap.spacing8.runSpacing8`，每个标签一个胶囊形 `container`。

![标签：原生 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/04_tags.png)

### 5. 渐变按钮

任何 Widget 都可以以 `.click(onTap: …)` 结尾，它会包一层（带防抖的）`GestureDetector`。没有预设 token 的值——比如渐变——退回到普通方法：`.gradient(...)`。

![渐变按钮：原生 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/05_button.png)

### 6. 真实场景：订单卡片

一个综合上面所有能力的完整组件。样式不再淹没结构，UI 的层次一眼就能看清。

![订单卡片：原生 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/06_order_card.png)

---

## 安装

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

本库已重新导出 `cached_network_image` 和 `flutter_staggered_grid_view`，无需再单独依赖。

## 快速上手

不需要任何初始化，导入即用：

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

## 链式调用的结构

```
<入口> . <样式 token…> . <终结符>
```

- **入口**：开始一条链。可以是顶层 getter（`container`、`row`、`column`、`stack`、`wrap`、`listview`、`gridview`……），也可以是扩展（`'文本'.text`、`'url'.image`、`'path'.asset`、`Icons.add.icon`、`'按钮'.elevatedButton`……）。
- **样式 token**：预定义的 getter，如 `.red`、`.f16`、`.p16`、`.rounded8`，顺序无关。
- **终结符**：真正构建出 Widget。按入口选择：

| 入口 | 终结符 |
|---|---|
| `container`、`sizedBox` | `.mk`（无子节点）或 `.child(widget)` |
| `'s'.text`、`'url'.image`、`.asset`、`.icon`、`.svg` | `.mk` |
| `row`、`column`、`stack`、`wrap` | `.children([...])`——永远不是 `.mk` |
| `'s'.elevatedButton` / `textButton` / `outlinedButton` | `.click(onTap: ...)` |
| `checkBox` | `.onChanged(value, (v) {})` |
| `radio` | `.onChanged(value, groupValue, (v) {})` |
| `listview`、`gridview` | `.builder(count, (ctx, i) => w)` 或 `.dataBuilder<T>(list, (ctx, i, item) => w)` |
| `ts` / `bd` | `.mk` → 返回 `TextStyle` / `BoxDecoration` 值 |

`.mk` 即 **"make"**。任何 Widget 还可以再用 `.click(onTap:)`、`.inkWellClick(onTap:)` 或 `.iconClick(onTap:)` 包一层点击。`.click` 默认会忽略距上一次点击 500 ms 以内的点击（全局生效），防止重复提交；需要快速连续点击的控件传 `debounce: false` 即可关闭。

## Token 速查表

没有预设的值，用方法形式：`.w(123)`、`.p(13)`、`.rounded(5)`、`.f(17.5)`、`.color(myColor)`。

| 维度 | Token | 预设取值 |
|---|---|---|
| 尺寸 | `wN` `hN` `sN`（正方形） | 1–20、22–98 偶数、55/65/75/85/95、100–400 步长 5 |
| 屏幕尺寸 | `wFull` `hFull` `wFull50` … | 百分比，步长 5（需先 `Tailwind.instance.init`） |
| 内边距 | `p` `pl` `pr` `pt` `pb` `ph` `pv` + N | 0–100 偶数 |
| 外边距 | `m` `ml` `mr` `mt` `mb` `mh` `mv` + N | 2–100 偶数 |
| 圆角 | `roundedN`、`roundedTl/Tr/Bl/Br/T/B/L/R` + N、`circle` | 1–10、12–50 偶数 |
| 边框宽度 | `borderN`、`borderT/R/B/L` + N、`borderDashed` | 0–10、12–50 偶数 |
| 字号 | `fN` | 5–40、42–60 偶数、65–100 步长 5 |
| 字重 | `thin` `light` `normal` `medium` `semibold` `bold` `extrabold` · `w100`…`w900` | |
| 文本 | `italic` `underline` `lineThrough` `maxLine1`…`maxLine9` `center` `left` `right` | |
| 间距 | `spacingN` `runSpacingN` | 2–32 偶数 |
| 颜色（填充） | `red` `blue100` `grey600` `redAccent` `black54` `white70` … | 全部 Material 颜色及色阶 |
| 文字颜色 | `textRed` `textWhite` … | |
| 边框颜色 | `borderRed` `borderGrey200` … | |
| 阴影 | `cardShadow` `shadowSm` `shadowMd` `shadowLg` `shadowXl` | Tailwind 阴影体系 |
| 透明度 | `opacity5` … `opacity95` | 步长 5 |
| 布局 | `expanded` `center` `spaceBetween` `spaceEvenly` `crossStart` `crossEnd` `min` | |
| 图片填充 | `cover` `contain` `fill` `fitWidth` `fitHeight` | |

完整、经过校验的词表见 [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md)。

## 屏幕适配（可选）

默认不做任何缩放——`container.w200.mk` 在任何设备上都是 200 逻辑像素。需要适配时，用你喜欢的任意库实现只有 4 个方法的 `SizeAdapter`，启动时安装一次即可：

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

详见 [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md)。

## 主题主色（可选）

想让 `.primary` / `.textPrimary` / `.borderPrimary` 跟随主题，并启用 `wFull` / `hFull` 系列，请在 `MaterialApp` 内部调用 `init`：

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

## 组件示例

### 文本

![文本](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/text_image.png)

```dart
'Hello world'.text.lightGreen.f30.bold.lineThrough.mk
'Price'.text.f14.grey600.maxLine1.mk
```

### 图标、SVG 与图片

![图标与图片](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_and_icon_image.png)

```dart
Icons.connected_tv_sharp.icon.redAccent.s100.mk
R.icAirPlay.svg.black.s100.mk
R.icDefPlaylist.asset.border2.borderLightGreen.rounded16.s100.mk
R.icDefPlaylist.asset.s100.circle.border2.borderLightGreen.mk
```

### 网络图片

![网络图片](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/url_image.png)

```dart
url.image.s100.mk
url.image.rounded12.s100.mk
url.image.border5.borderBrown.circle.s100.mk
// custom loading / error widgets instead of the default shimmer
url.image.rounded12.s100.placeBuilder((_, __) => loading).errorBuilder((_, __, ___) => broken).mk
```

### Container

![Container](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/container_image.png)

```dart
container.s100.circle.orangeAccent.borderBrown.cardShadow.border5.mk
container.s100.circle.amberAccent.borderBrown.cardShadow.center.border5.child(const Text("I'm hero"))
```

### 按钮

![按钮](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/button_image.png)

```dart
'Text Button'.textButton.textWhite.redAccent.borderGreen.click(onTap: () {})
'Text Button'.textButton.yellow.icon(Icons.ac_unit).rounded8.borderGreen.click(onTap: () {})
'Elevated Button'.elevatedButton.blue.textWhite.click(onTap: () {})
'Outline Button'.outlinedButton.icon(Icons.ac_unit).borderRed.border2.click(onTap: () {})
iconButton.icon(Icons.ac_unit).green.click(onTap: () {})
Icons.ac_unit.icon.redAccent.iconClick(onTap: () {})
```

### CheckBox 与 Radio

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

## Demo 应用

[`example/`](example/) 中的所有 Demo 页面都用 flutter_tailwind 编写（`cd example && flutter run`）。

| Facebook | 微信 | 外卖 | 电影 |
|---|---|---|---|
| ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/facebook_01.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/wechat.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_food.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_movie.jpg) |

## 更多文档

- [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md) —— 权威 API 参考：精确的 token 词表、入口 → 终结符对照、builder → 样式维度矩阵。**用 AI 助手写代码？让它先读这份。**
- [`doc/getting-started.md`](doc/getting-started.md) —— 安装、最小用法、屏幕适配、主题色
- [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md) —— `SizeAdapter` 配置
- [`doc/patterns/spacing.md`](doc/patterns/spacing.md) —— `spacing*` 与手动占位的取舍
- [`CHANGELOG.md`](CHANGELOG.md) —— 版本记录与 v1 → v2 迁移说明

> 本库**不使用** `build_runner`。`lib/src/` 下的 `.g.dart` 文件是手写的 `part` 文件。

## 许可证

[BSD-3-Clause](LICENSE)
