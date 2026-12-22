# flutter_tailwind

[English](README.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | **Deutsch** | [Français](README.fr.md)

[![pub package](https://img.shields.io/pub/v/flutter_tailwind.svg)](https://pub.dev/packages/flutter_tailwind)
[![license](https://img.shields.io/github/license/fastcode555/flutter_tailwind)](LICENSE)
[![CI](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml/badge.svg)](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml)

**Verkettete Utilities im Stil von Tailwind CSS für Flutter.** Beschreiben Sie den Stil eines Widgets als kurze Kette von Tokens statt mit verschachtelten Konstruktoren:

```dart
'Hello'.text.f16.bold.red.mk
container.s100.white.rounded12.shadowMd.child(child)
row.p16.spacing12.children([a, b, c])
```

Jede Kette wird zu genau den gewöhnlichen Flutter-Widgets kompiliert, die Sie sonst von Hand geschrieben hätten (`Container`, `Text`, `Row`, `DecoratedBox`…). Keine Codegenerierung, keine Laufzeitmagie, kein neuer Widget-Baum, den Sie lernen müssen.

---

## Inhalt

- [Nativ vs flutter_tailwind](#nativ-vs-flutter_tailwind)
- [Installation](#installation)
- [Schnellstart](#schnellstart)
- [Wie eine Kette funktioniert](#wie-eine-kette-funktioniert)
- [Token-Spickzettel](#token-spickzettel)
- [Bildschirmanpassung (optional)](#bildschirmanpassung-optional)
- [Primärfarbe des Themes (optional)](#primärfarbe-des-themes-optional)
- [Widget-Galerie](#widget-galerie)
- [Demo-Apps](#demo-apps)
- [Weitere Dokumentation](#weitere-dokumentation)

---

## Nativ vs flutter_tailwind

Jedes der folgenden Bilder zeigt dieselbe UI auf zwei Arten geschrieben – links reines Flutter, rechts `flutter_tailwind` – sowie die **tatsächlich gerenderte Ausgabe** beider Varianten.

Diese Bilder sind keine Mock-ups. Sie werden von einem Widget-Test ([`test/readme_compare/`](test/readme_compare/)) erzeugt, der beide Versionen rendert, **prüft, dass sie pixelidentisch sind**, und den exakt ausgeführten Code in das Bild schreibt. Neu erzeugen lassen sie sich mit `tool/gen_readme_compare.sh`.

| # | Szenario | Nativ (Zeilen / Zeichen) | flutter_tailwind (Zeilen / Zeichen) | Eingesparte Zeichen |
|---|---|---|---|---|
| 1 | Textstile | 30 / 407 | 5 / 180 | **56%** |
| 2 | Karten-Container | 27 / 426 | 3 / 111 | **74%** |
| 3 | Listeneintrag | 43 / 643 | 9 / 277 | **57%** |
| 4 | Tag-Chips | 18 / 283 | 5 / 125 | **56%** |
| 5 | Verlaufs-Button | 43 / 661 | 7 / 237 | **64%** |
| 6 | Praxisbeispiel: Bestellkarte | 118 / 1775 | 23 / 651 | **63%** |

### 1. Textstile

Schriftgröße, Schriftstärke, Farbe und Dekoration werden zu Tokens: `.f24.bold.indigo`, `.lineThrough`. Eine `column` nimmt `.spacing8` statt `SizedBox`-Abstandhaltern.

![Textstile: nativ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/01_text.png)

### 2. Karten-Container

Padding, Radius, Rahmen und Schatten in einer Zeile. `shadowMd` ist ein Preset, das Tailwinds `shadow-md` entspricht (zwei übereinanderliegende `BoxShadow`s).

![Karten-Container: nativ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/02_card.png)

### 3. Listeneintrag

`row` / `column` akzeptieren Farbe, Padding und Abstände direkt – kein umschließender `Container`, keine `SizedBox` zwischen den Kindern, und `.expanded` ersetzt den `Expanded(child: …)`-Wrapper.

![Listeneintrag: nativ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/03_list_tile.png)

### 4. Tag-Chips

`wrap.spacing8.runSpacing8` plus ein pillenförmiger `container` pro Tag.

![Tag-Chips: nativ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/04_tags.png)

### 5. Verlaufs-Button

Jedes Widget kann mit `.click(onTap: …)` enden, was es in einen (entprellten) `GestureDetector` einbettet. Alles ohne Preset-Token – etwa ein Farbverlauf – fällt auf eine reguläre Methode zurück: `.gradient(...)`.

![Verlaufs-Button: nativ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/05_button.png)

### 6. Praxisbeispiel: Bestellkarte

Eine vollständige Komponente, die alles oben Gezeigte kombiniert. Die Struktur der UI ist auf einen Blick lesbar, weil das Styling sie nicht mehr verdeckt.

![Bestellkarte: nativ vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/06_order_card.png)

---

## Installation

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

Das Paket re-exportiert `cached_network_image` und `flutter_staggered_grid_view`, sodass Sie diese nicht separat als Abhängigkeit hinzufügen müssen.

## Schnellstart

Keine Initialisierung nötig – einfach importieren und verwenden:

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

## Wie eine Kette funktioniert

```
<entry> . <style tokens…> . <terminator>
```

- **Einstiegspunkt** (Entry) startet die Kette: ein Top-Level-Getter (`container`, `row`, `column`, `stack`, `wrap`, `listview`, `gridview`…) oder eine Extension (`'text'.text`, `'url'.image`, `'path'.asset`, `Icons.add.icon`, `'Label'.elevatedButton`…).
- **Stil-Tokens** sind vordefinierte Getter wie `.red`, `.f16`, `.p16`, `.rounded8`. Die Reihenfolge spielt keine Rolle.
- **Terminator** baut das Widget. Wählen Sie ihn anhand des Einstiegspunkts:

| Einstiegspunkt | Terminator |
|---|---|
| `container`, `sizedBox` | `.mk` (ohne Kind) oder `.child(widget)` |
| `'s'.text`, `'url'.image`, `.asset`, `.icon`, `.svg` | `.mk` |
| `row`, `column`, `stack`, `wrap` | `.children([...])` – niemals `.mk` |
| `'s'.elevatedButton` / `textButton` / `outlinedButton` | `.click(onTap: ...)` |
| `checkBox` | `.onChanged(value, (v) {})` |
| `radio` | `.onChanged(value, groupValue, (v) {})` |
| `listview`, `gridview` | `.builder(count, (ctx, i) => w)` oder `.dataBuilder<T>(list, (ctx, i, item) => w)` |
| `ts` / `bd` | `.mk` → liefert einen `TextStyle`- / `BoxDecoration`-Wert |

`.mk` steht für **„make“**. Jedes Widget kann zusätzlich mit `.click(onTap:)`, `.inkWellClick(onTap:)` oder `.iconClick(onTap:)` umschlossen werden. `.click` ignoriert standardmäßig Taps innerhalb von 500 ms nach dem vorherigen (app-weit), um doppelte Aktionen zu verhindern; für Bedienelemente, die schnell hintereinander angetippt werden, `debounce: false` übergeben.

## Token-Spickzettel

Wenn es für einen Wert kein Preset gibt, verwenden Sie die Methodenform: `.w(123)`, `.p(13)`, `.rounded(5)`, `.f(17.5)`, `.color(myColor)`.

| Achse | Tokens | Preset-Werte |
|---|---|---|
| Größe | `wN` `hN` `sN` (quadratisch) | 1–20, gerade 22–98, 55/65/75/85/95, 100–400 in 5er-Schritten |
| Bildschirmgröße | `wFull` `hFull` `wFull50` … | Prozentwerte in 5er-Schritten (erfordert `Tailwind.instance.init`) |
| Padding | `p` `pl` `pr` `pt` `pb` `ph` `pv` + N | 0–100, gerade |
| Margin | `m` `ml` `mr` `mt` `mb` `mh` `mv` + N | 2–100, gerade |
| Radius | `roundedN`, `roundedTl/Tr/Bl/Br/T/B/L/R` + N, `circle` | 1–10, gerade 12–50 |
| Rahmenbreite | `borderN`, `borderT/R/B/L` + N, `borderDashed` | 0–10, gerade 12–50 |
| Schriftgröße | `fN` | 5–40, gerade 42–60, 65–100 in 5er-Schritten |
| Schriftstärke | `thin` `light` `normal` `medium` `semibold` `bold` `extrabold` · `w100`…`w900` | |
| Text | `italic` `underline` `lineThrough` `maxLine1`…`maxLine9` `center` `left` `right` | |
| Abstand | `spacingN` `runSpacingN` | 2–32, gerade |
| Farbe (Füllung) | `red` `blue100` `grey600` `redAccent` `black54` `white70` … | alle Material-Farben und -Abstufungen |
| Textfarbe | `textRed` `textWhite` … | |
| Rahmenfarbe | `borderRed` `borderGrey200` … | |
| Schatten | `cardShadow` `shadowSm` `shadowMd` `shadowLg` `shadowXl` | Tailwind-Schattenskala |
| Deckkraft | `opacity5` … `opacity95` | 5er-Schritte |
| Layout | `expanded` `center` `spaceBetween` `spaceEvenly` `crossStart` `crossEnd` `min` | |
| Bildeinpassung | `cover` `contain` `fill` `fitWidth` `fitHeight` | |

Das vollständige, verifizierte Vokabular finden Sie in [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md).

## Bildschirmanpassung (optional)

Standardmäßig wird nichts skaliert – `container.w200.mk` ist überall 200 logische Pixel groß. Zum Skalieren implementieren Sie den `SizeAdapter` mit seinen 4 Methoden mit einer beliebigen Bibliothek Ihrer Wahl und installieren ihn einmalig:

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

Siehe [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md).

## Primärfarbe des Themes (optional)

Um `.primary` / `.textPrimary` / `.borderPrimary` an Ihr Theme zu binden und die `wFull` / `hFull`-Familie zu aktivieren, rufen Sie `init` innerhalb von `MaterialApp` auf:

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

## Widget-Galerie

### Text

![Text](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/text_image.png)

```dart
'Hello world'.text.lightGreen.f30.bold.lineThrough.mk
'Price'.text.f14.grey600.maxLine1.mk
```

### Icon, SVG und Bilder

![Icons und Bilder](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_and_icon_image.png)

```dart
Icons.connected_tv_sharp.icon.redAccent.s100.mk
R.icAirPlay.svg.black.s100.mk
R.icDefPlaylist.asset.border2.borderLightGreen.rounded16.s100.mk
R.icDefPlaylist.asset.s100.circle.border2.borderLightGreen.mk
```

### Netzwerkbild

![Netzwerkbild](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/url_image.png)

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

### Buttons

![Buttons](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/button_image.png)

```dart
'Text Button'.textButton.textWhite.redAccent.borderGreen.click(onTap: () {})
'Text Button'.textButton.yellow.icon(Icons.ac_unit).rounded8.borderGreen.click(onTap: () {})
'Elevated Button'.elevatedButton.blue.textWhite.click(onTap: () {})
'Outline Button'.outlinedButton.icon(Icons.ac_unit).borderRed.border2.click(onTap: () {})
iconButton.icon(Icons.ac_unit).green.click(onTap: () {})
Icons.ac_unit.icon.redAccent.iconClick(onTap: () {})
```

### CheckBox und Radio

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

## Demo-Apps

Alle Demo-Screens in [`example/`](example/) sind mit flutter_tailwind geschrieben (`cd example && flutter run`).

| Facebook | WeChat | Essenslieferung | Film |
|---|---|---|---|
| ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/facebook_01.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/wechat.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_food.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_movie.jpg) |

## Weitere Dokumentation

- [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md) – die maßgebliche API-Referenz: exaktes Token-Vokabular, Zuordnung Einstiegspunkt → Terminator, Matrix Builder → Achse. **Schreiben Sie Code mit einem KI-Assistenten? Verweisen Sie ihn hierher.**
- [`doc/getting-started.md`](doc/getting-started.md) – Installation, minimale Verwendung, Bildschirmanpassung, Theme-Farbe
- [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md) – Einrichtung des `SizeAdapter`
- [`doc/patterns/spacing.md`](doc/patterns/spacing.md) – `spacing*` vs. manuelle Abstandhalter
- [`CHANGELOG.md`](CHANGELOG.md) – Release Notes und Migration von v1 → v2

> Diese Bibliothek verwendet **kein** `build_runner`. Die `.g.dart`-Dateien unter `lib/src/` sind handgeschriebene `part`-Dateien.

## Lizenz

[BSD-3-Clause](LICENSE)
