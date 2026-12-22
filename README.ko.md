# flutter_tailwind

[English](README.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | **한국어** | [Deutsch](README.de.md) | [Français](README.fr.md)

[![pub package](https://img.shields.io/pub/v/flutter_tailwind.svg)](https://pub.dev/packages/flutter_tailwind)
[![license](https://img.shields.io/github/license/fastcode555/flutter_tailwind)](LICENSE)
[![CI](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml/badge.svg)](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml)

**Flutter를 위한 Tailwind CSS 스타일의 체인형 유틸리티입니다.** 중첩된 생성자 대신 짧은 토큰 체인으로 위젯의 스타일을 기술합니다.

```dart
'Hello'.text.f16.bold.red.mk
container.s100.white.rounded12.shadowMd.child(child)
row.p16.spacing12.children([a, b, c])
```

모든 체인은 여러분이 직접 작성했을 일반적인 Flutter 위젯(`Container`, `Text`, `Row`, `DecoratedBox`…)으로 컴파일됩니다. 코드 생성도, 런타임 마법도, 새로 배워야 할 위젯 트리도 없습니다.

---

## 목차

- [네이티브 vs flutter_tailwind](#네이티브-vs-flutter_tailwind)
- [설치](#설치)
- [빠른 시작](#빠른-시작)
- [체인의 동작 방식](#체인의-동작-방식)
- [토큰 치트 시트](#토큰-치트-시트)
- [화면 적응 (선택 사항)](#화면-적응-선택-사항)
- [테마 기본 색상 (선택 사항)](#테마-기본-색상-선택-사항)
- [위젯 갤러리](#위젯-갤러리)
- [데모 앱](#데모-앱)
- [추가 문서](#추가-문서)

---

## 네이티브 vs flutter_tailwind

아래의 각 이미지는 동일한 UI를 두 가지 방식으로 작성한 것으로, 왼쪽은 순수 Flutter, 오른쪽은 `flutter_tailwind`이며 각각의 **실제 렌더링 결과**를 함께 보여 줍니다.

이 이미지들은 목업이 아닙니다. 위젯 테스트([`test/readme_compare/`](test/readme_compare/))가 두 버전을 모두 렌더링하고 **픽셀 단위로 동일한지 검증**한 뒤, 실제로 실행된 코드를 그대로 이미지에 출력하여 생성합니다. `tool/gen_readme_compare.sh`로 다시 생성할 수 있습니다.

| # | 시나리오 | 네이티브 (줄 / 문자) | flutter_tailwind (줄 / 문자) | 절감된 문자 수 |
|---|---|---|---|---|
| 1 | 텍스트 스타일 | 30 / 407 | 5 / 180 | **56%** |
| 2 | 카드 컨테이너 | 27 / 426 | 3 / 111 | **74%** |
| 3 | 리스트 타일 | 43 / 643 | 9 / 277 | **57%** |
| 4 | 태그 칩 | 18 / 283 | 5 / 125 | **56%** |
| 5 | 그라디언트 버튼 | 43 / 661 | 7 / 237 | **64%** |
| 6 | 실전 주문 카드 | 118 / 1775 | 23 / 651 | **63%** |

### 1. 텍스트 스타일

글꼴 크기, 굵기, 색상, 장식이 토큰이 됩니다: `.f24.bold.indigo`, `.lineThrough`. `column`은 `SizedBox` 간격 위젯 대신 `.spacing8`을 사용합니다.

![텍스트 스타일: 네이티브 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/01_text.png)

### 2. 카드 컨테이너

패딩, 모서리 반경, 테두리, 그림자를 한 줄로 지정합니다. `shadowMd`는 Tailwind의 `shadow-md`(두 겹의 `BoxShadow`)에 대응하는 프리셋입니다.

![카드 컨테이너: 네이티브 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/02_card.png)

### 3. 리스트 타일

`row` / `column`은 색상, 패딩, 간격을 직접 받습니다. 감싸는 `Container`도, 자식 사이의 `SizedBox`도 필요 없으며, `.expanded`가 `Expanded(child: …)` 래퍼를 대신합니다.

![리스트 타일: 네이티브 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/03_list_tile.png)

### 4. 태그 칩

`wrap.spacing8.runSpacing8`에 태그마다 알약 모양의 `container`를 더합니다.

![태그 칩: 네이티브 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/04_tags.png)

### 5. 그라디언트 버튼

모든 위젯은 `.click(onTap: …)`으로 끝낼 수 있으며, 이는 위젯을 (디바운스된) `GestureDetector`로 감쌉니다. 그라디언트처럼 프리셋 토큰이 없는 것은 일반 메서드로 대체합니다: `.gradient(...)`.

![그라디언트 버튼: 네이티브 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/05_button.png)

### 6. 실전 예제: 주문 카드

위의 모든 요소를 결합한 완전한 컴포넌트입니다. 스타일 코드가 더 이상 구조를 가리지 않으므로 UI의 구조를 한눈에 읽을 수 있습니다.

![주문 카드: 네이티브 vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/06_order_card.png)

---

## 설치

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

이 패키지는 `cached_network_image`와 `flutter_staggered_grid_view`를 다시 내보내므로(re-export) 별도로 의존성을 추가할 필요가 없습니다.

## 빠른 시작

초기화는 필요 없습니다. import해서 바로 사용하면 됩니다.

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

## 체인의 동작 방식

```
<entry> . <style tokens…> . <terminator>
```

- **진입점(Entry)** 은 체인을 시작합니다. 최상위 getter(`container`, `row`, `column`, `stack`, `wrap`, `listview`, `gridview`…) 또는 확장(`'text'.text`, `'url'.image`, `'path'.asset`, `Icons.add.icon`, `'Label'.elevatedButton`…)입니다.
- **스타일 토큰** 은 `.red`, `.f16`, `.p16`, `.rounded8` 같은 미리 정의된 getter입니다. 순서는 상관없습니다.
- **종결자(Terminator)** 는 위젯을 생성합니다. 진입점에 따라 선택합니다.

| 진입점 | 종결자 |
|---|---|
| `container`, `sizedBox` | `.mk` (자식 없음) 또는 `.child(widget)` |
| `'s'.text`, `'url'.image`, `.asset`, `.icon`, `.svg` | `.mk` |
| `row`, `column`, `stack`, `wrap` | `.children([...])` — `.mk`는 절대 사용하지 않음 |
| `'s'.elevatedButton` / `textButton` / `outlinedButton` | `.click(onTap: ...)` |
| `checkBox` | `.onChanged(value, (v) {})` |
| `radio` | `.onChanged(value, groupValue, (v) {})` |
| `listview`, `gridview` | `.builder(count, (ctx, i) => w)` 또는 `.dataBuilder<T>(list, (ctx, i, item) => w)` |
| `ts` / `bd` | `.mk` → `TextStyle` / `BoxDecoration` 값을 반환 |

`.mk`는 **"make"** 를 의미합니다. 모든 위젯은 추가로 `.click(onTap:)`, `.inkWellClick(onTap:)` 또는 `.iconClick(onTap:)`으로 감쌀 수 있습니다. `.click`은 기본적으로 직전 탭으로부터 500 ms 이내의 탭을 무시합니다(앱 전체 공통). 중복 제출을 막기 위한 것으로, 빠르게 연속으로 탭해야 하는 컨트롤에는 `debounce: false`를 전달하세요.

## 토큰 치트 시트

값에 프리셋이 없으면 메서드 형식을 사용합니다: `.w(123)`, `.p(13)`, `.rounded(5)`, `.f(17.5)`, `.color(myColor)`.

| 축 | 토큰 | 프리셋 값 |
|---|---|---|
| 크기 | `wN` `hN` `sN` (정사각형) | 1–20, 22–98 짝수, 55/65/75/85/95, 100–400 5 단위 |
| 화면 크기 | `wFull` `hFull` `wFull50` … | 5 단위 백분율 (`Tailwind.instance.init` 필요) |
| 패딩 | `p` `pl` `pr` `pt` `pb` `ph` `pv` + N | 0–100 짝수 |
| 마진 | `m` `ml` `mr` `mt` `mb` `mh` `mv` + N | 2–100 짝수 |
| 모서리 반경 | `roundedN`, `roundedTl/Tr/Bl/Br/T/B/L/R` + N, `circle` | 1–10, 12–50 짝수 |
| 테두리 두께 | `borderN`, `borderT/R/B/L` + N, `borderDashed` | 0–10, 12–50 짝수 |
| 글꼴 크기 | `fN` | 5–40, 42–60 짝수, 65–100 5 단위 |
| 글꼴 굵기 | `thin` `light` `normal` `medium` `semibold` `bold` `extrabold` · `w100`…`w900` | |
| 텍스트 | `italic` `underline` `lineThrough` `maxLine1`…`maxLine9` `center` `left` `right` | |
| 간격 | `spacingN` `runSpacingN` | 2–32 짝수 |
| 색상 (채우기) | `red` `blue100` `grey600` `redAccent` `black54` `white70` … | 모든 Material 색상 및 음영 |
| 텍스트 색상 | `textRed` `textWhite` … | |
| 테두리 색상 | `borderRed` `borderGrey200` … | |
| 그림자 | `cardShadow` `shadowSm` `shadowMd` `shadowLg` `shadowXl` | Tailwind 그림자 스케일 |
| 불투명도 | `opacity5` … `opacity95` | 5 단위 |
| 레이아웃 | `expanded` `center` `spaceBetween` `spaceEvenly` `crossStart` `crossEnd` `min` | |
| 이미지 맞춤 | `cover` `contain` `fill` `fitWidth` `fitHeight` | |

검증된 전체 어휘는 [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md)에 있습니다.

## 화면 적응 (선택 사항)

기본적으로는 스케일링이 일어나지 않습니다. `container.w200.mk`는 어디서나 200 논리 픽셀입니다. 스케일링하려면 원하는 라이브러리로 4개 메서드짜리 `SizeAdapter`를 구현하고 한 번만 설치하면 됩니다.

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

[`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md)를 참고하세요.

## 테마 기본 색상 (선택 사항)

`.primary` / `.textPrimary` / `.borderPrimary`를 테마에 연결하고 `wFull` / `hFull` 계열을 활성화하려면 `MaterialApp` 내부에서 `init`을 호출합니다.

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

## 위젯 갤러리

### 텍스트

![텍스트](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/text_image.png)

```dart
'Hello world'.text.lightGreen.f30.bold.lineThrough.mk
'Price'.text.f14.grey600.maxLine1.mk
```

### 아이콘, SVG 및 이미지

![아이콘과 이미지](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_and_icon_image.png)

```dart
Icons.connected_tv_sharp.icon.redAccent.s100.mk
R.icAirPlay.svg.black.s100.mk
R.icDefPlaylist.asset.border2.borderLightGreen.rounded16.s100.mk
R.icDefPlaylist.asset.s100.circle.border2.borderLightGreen.mk
```

### 네트워크 이미지

![네트워크 이미지](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/url_image.png)

```dart
url.image.s100.mk
url.image.rounded12.s100.mk
url.image.border5.borderBrown.circle.s100.mk
// custom loading / error widgets instead of the default shimmer
url.image.rounded12.s100.placeBuilder((_, __) => loading).errorBuilder((_, __, ___) => broken).mk
```

### 컨테이너

![컨테이너](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/container_image.png)

```dart
container.s100.circle.orangeAccent.borderBrown.cardShadow.border5.mk
container.s100.circle.amberAccent.borderBrown.cardShadow.center.border5.child(const Text("I'm hero"))
```

### 버튼

![버튼](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/button_image.png)

```dart
'Text Button'.textButton.textWhite.redAccent.borderGreen.click(onTap: () {})
'Text Button'.textButton.yellow.icon(Icons.ac_unit).rounded8.borderGreen.click(onTap: () {})
'Elevated Button'.elevatedButton.blue.textWhite.click(onTap: () {})
'Outline Button'.outlinedButton.icon(Icons.ac_unit).borderRed.border2.click(onTap: () {})
iconButton.icon(Icons.ac_unit).green.click(onTap: () {})
Icons.ac_unit.icon.redAccent.iconClick(onTap: () {})
```

### CheckBox 및 Radio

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

## 데모 앱

[`example/`](example/)의 모든 데모 화면은 flutter_tailwind로 작성되었습니다(`cd example && flutter run`).

| Facebook | WeChat | 음식 배달 | 영화 |
|---|---|---|---|
| ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/facebook_01.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/wechat.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_food.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_movie.jpg) |

## 추가 문서

- [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md) — 권위 있는 API 레퍼런스: 정확한 토큰 어휘, 진입점 → 종결자 매핑, 빌더 → 축 매트릭스. **AI 어시스턴트로 코드를 작성하나요? 이 문서를 알려 주세요.**
- [`doc/getting-started.md`](doc/getting-started.md) — 설치, 최소 사용법, 화면 적응, 테마 색상
- [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md) — `SizeAdapter` 설정
- [`doc/patterns/spacing.md`](doc/patterns/spacing.md) — `spacing*` vs 수동 간격 위젯
- [`CHANGELOG.md`](CHANGELOG.md) — 릴리스 노트 및 v1 → v2 마이그레이션

> 이 라이브러리는 `build_runner`를 사용하지 **않습니다**. `lib/src/` 아래의 `.g.dart` 파일은 직접 작성한 `part` 파일입니다.

## 라이선스

[BSD-3-Clause](LICENSE)
