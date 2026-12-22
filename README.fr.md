# flutter_tailwind

[English](README.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Deutsch](README.de.md) | **Français**

[![pub package](https://img.shields.io/pub/v/flutter_tailwind.svg)](https://pub.dev/packages/flutter_tailwind)
[![license](https://img.shields.io/github/license/fastcode555/flutter_tailwind)](LICENSE)
[![CI](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml/badge.svg)](https://github.com/fastcode555/flutter_tailwind/actions/workflows/build.yml)

**Des utilitaires chaînés à la Tailwind CSS pour Flutter.** Décrivez le style d'un widget sous la forme d'une courte chaîne de tokens plutôt que de constructeurs imbriqués :

```dart
'Hello'.text.f16.bold.red.mk
container.s100.white.rounded12.shadowMd.child(child)
row.p16.spacing12.children([a, b, c])
```

Chaque chaîne se compile en widgets Flutter ordinaires, ceux que vous auriez écrits à la main (`Container`, `Text`, `Row`, `DecoratedBox`…). Pas de génération de code, pas de magie à l'exécution, pas de nouvel arbre de widgets à apprendre.

---

## Sommaire

- [Natif vs flutter_tailwind](#natif-vs-flutter_tailwind)
- [Installation](#installation)
- [Démarrage rapide](#démarrage-rapide)
- [Comment fonctionne une chaîne](#comment-fonctionne-une-chaîne)
- [Aide-mémoire des tokens](#aide-mémoire-des-tokens)
- [Adaptation à l'écran (facultatif)](#adaptation-à-lécran-facultatif)
- [Couleur primaire du thème (facultatif)](#couleur-primaire-du-thème-facultatif)
- [Galerie de widgets](#galerie-de-widgets)
- [Applications de démonstration](#applications-de-démonstration)
- [Documentation complémentaire](#documentation-complémentaire)

---

## Natif vs flutter_tailwind

Chaque image ci-dessous présente la même interface écrite de deux façons — Flutter pur à gauche, `flutter_tailwind` à droite — ainsi que le **rendu réel** de chacune.

Ces images ne sont pas des maquettes. Elles sont générées par un test de widget ([`test/readme_compare/`](test/readme_compare/)) qui effectue le rendu des deux versions, **vérifie qu'elles sont identiques au pixel près**, puis imprime dans l'image le code exact qui a été exécuté. Pour les régénérer, utilisez `tool/gen_readme_compare.sh`.

| # | Scénario | Natif (lignes / caractères) | flutter_tailwind (lignes / caractères) | Caractères économisés |
|---|---|---|---|---|
| 1 | Styles de texte | 30 / 407 | 5 / 180 | **56%** |
| 2 | Conteneur de type carte | 27 / 426 | 3 / 111 | **74%** |
| 3 | Élément de liste | 43 / 643 | 9 / 277 | **57%** |
| 4 | Étiquettes (chips) | 18 / 283 | 5 / 125 | **56%** |
| 5 | Bouton en dégradé | 43 / 661 | 7 / 237 | **64%** |
| 6 | Carte de commande réelle | 118 / 1775 | 23 / 651 | **63%** |

### 1. Styles de texte

La taille de police, la graisse, la couleur et la décoration deviennent des tokens : `.f24.bold.indigo`, `.lineThrough`. Une `column` utilise `.spacing8` au lieu d'espaceurs `SizedBox`.

![Styles de texte : natif vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/01_text.png)

### 2. Conteneur de type carte

Marges internes, arrondi, bordure et ombre sur une seule ligne. `shadowMd` est un préréglage qui correspond au `shadow-md` de Tailwind (deux `BoxShadow` superposées).

![Conteneur de type carte : natif vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/02_card.png)

### 3. Élément de liste

`row` / `column` acceptent directement la couleur, les marges internes et l'espacement — pas de `Container` englobant, pas de `SizedBox` entre les enfants, et `.expanded` remplace l'enveloppe `Expanded(child: …)`.

![Élément de liste : natif vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/03_list_tile.png)

### 4. Étiquettes (chips)

`wrap.spacing8.runSpacing8` plus un `container` en forme de pilule pour chaque étiquette.

![Étiquettes : natif vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/04_tags.png)

### 5. Bouton en dégradé

N'importe quel widget peut se terminer par `.click(onTap: …)`, qui l'enveloppe dans un `GestureDetector` (avec anti-rebond). Tout ce qui n'a pas de token prédéfini — comme un dégradé — revient à une méthode classique : `.gradient(...)`.

![Bouton en dégradé : natif vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/05_button.png)

### 6. Cas réel : carte de commande

Un composant complet qui combine tout ce qui précède. La structure de l'interface se lit d'un coup d'œil, car le style ne la masque plus.

![Carte de commande : natif vs flutter_tailwind](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/compare/06_order_card.png)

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

Le package réexporte `cached_network_image` et `flutter_staggered_grid_view` : vous n'avez donc pas besoin d'en dépendre séparément.

## Démarrage rapide

Aucune initialisation n'est nécessaire — il suffit d'importer et d'utiliser :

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

## Comment fonctionne une chaîne

```
<entry> . <style tokens…> . <terminator>
```

- L'**entrée** démarre la chaîne : un getter de premier niveau (`container`, `row`, `column`, `stack`, `wrap`, `listview`, `gridview`…) ou une extension (`'text'.text`, `'url'.image`, `'path'.asset`, `Icons.add.icon`, `'Label'.elevatedButton`…).
- Les **tokens de style** sont des getters prédéfinis tels que `.red`, `.f16`, `.p16`, `.rounded8`. L'ordre n'a pas d'importance.
- Le **terminateur** construit le widget. Choisissez-le en fonction de l'entrée :

| Entrée | Terminateur |
|---|---|
| `container`, `sizedBox` | `.mk` (sans enfant) ou `.child(widget)` |
| `'s'.text`, `'url'.image`, `.asset`, `.icon`, `.svg` | `.mk` |
| `row`, `column`, `stack`, `wrap` | `.children([...])` — jamais `.mk` |
| `'s'.elevatedButton` / `textButton` / `outlinedButton` | `.click(onTap: ...)` |
| `checkBox` | `.onChanged(value, (v) {})` |
| `radio` | `.onChanged(value, groupValue, (v) {})` |
| `listview`, `gridview` | `.builder(count, (ctx, i) => w)` ou `.dataBuilder<T>(list, (ctx, i, item) => w)` |
| `ts` / `bd` | `.mk` → renvoie une valeur `TextStyle` / `BoxDecoration` |

`.mk` signifie **« make »** (construire). Tout widget peut en outre être enveloppé avec `.click(onTap:)`, `.inkWellClick(onTap:)` ou `.iconClick(onTap:)`. Par défaut, `.click` ignore un tap survenant moins de 500 ms après le précédent (dans toute l’application) pour éviter les doubles envois ; passez `debounce: false` pour les contrôles destinés à être touchés en succession rapide.

## Aide-mémoire des tokens

Lorsqu'une valeur n'a pas de préréglage, utilisez la forme méthode : `.w(123)`, `.p(13)`, `.rounded(5)`, `.f(17.5)`, `.color(myColor)`.

| Axe | Tokens | Valeurs prédéfinies |
|---|---|---|
| Taille | `wN` `hN` `sN` (carré) | 1–20, pairs de 22 à 98, 55/65/75/85/95, 100–400 par pas de 5 |
| Taille d'écran | `wFull` `hFull` `wFull50` … | pourcentages par pas de 5 (nécessite `Tailwind.instance.init`) |
| Marge interne | `p` `pl` `pr` `pt` `pb` `ph` `pv` + N | 0–100, pairs |
| Marge externe | `m` `ml` `mr` `mt` `mb` `mh` `mv` + N | 2–100, pairs |
| Arrondi | `roundedN`, `roundedTl/Tr/Bl/Br/T/B/L/R` + N, `circle` | 1–10, pairs de 12 à 50 |
| Épaisseur de bordure | `borderN`, `borderT/R/B/L` + N, `borderDashed` | 0–10, pairs de 12 à 50 |
| Taille de police | `fN` | 5–40, pairs de 42 à 60, 65–100 par pas de 5 |
| Graisse de police | `thin` `light` `normal` `medium` `semibold` `bold` `extrabold` · `w100`…`w900` | |
| Texte | `italic` `underline` `lineThrough` `maxLine1`…`maxLine9` `center` `left` `right` | |
| Espacement | `spacingN` `runSpacingN` | 2–32, pairs |
| Couleur (remplissage) | `red` `blue100` `grey600` `redAccent` `black54` `white70` … | toutes les couleurs et nuances Material |
| Couleur du texte | `textRed` `textWhite` … | |
| Couleur de bordure | `borderRed` `borderGrey200` … | |
| Ombre | `cardShadow` `shadowSm` `shadowMd` `shadowLg` `shadowXl` | échelle d'ombres de Tailwind |
| Opacité | `opacity5` … `opacity95` | par pas de 5 |
| Disposition | `expanded` `center` `spaceBetween` `spaceEvenly` `crossStart` `crossEnd` `min` | |
| Ajustement d'image | `cover` `contain` `fill` `fitWidth` `fitHeight` | |

Le vocabulaire complet et vérifié se trouve dans [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md).

## Adaptation à l'écran (facultatif)

Aucune mise à l'échelle n'est appliquée par défaut — `container.w200.mk` mesure 200 pixels logiques partout. Pour mettre à l'échelle, implémentez le `SizeAdapter` à 4 méthodes avec la bibliothèque de votre choix et installez-le une seule fois :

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

Voir [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md).

## Couleur primaire du thème (facultatif)

Pour lier `.primary` / `.textPrimary` / `.borderPrimary` à votre thème et activer la famille `wFull` / `hFull`, appelez `init` depuis l'intérieur de `MaterialApp` :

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

## Galerie de widgets

### Texte

![Texte](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/text_image.png)

```dart
'Hello world'.text.lightGreen.f30.bold.lineThrough.mk
'Price'.text.f14.grey600.maxLine1.mk
```

### Icône, SVG et images

![Icônes et images](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/image_and_icon_image.png)

```dart
Icons.connected_tv_sharp.icon.redAccent.s100.mk
R.icAirPlay.svg.black.s100.mk
R.icDefPlaylist.asset.border2.borderLightGreen.rounded16.s100.mk
R.icDefPlaylist.asset.s100.circle.border2.borderLightGreen.mk
```

### Image réseau

![Image réseau](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/url_image.png)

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

### Boutons

![Boutons](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/button_image.png)

```dart
'Text Button'.textButton.textWhite.redAccent.borderGreen.click(onTap: () {})
'Text Button'.textButton.yellow.icon(Icons.ac_unit).rounded8.borderGreen.click(onTap: () {})
'Elevated Button'.elevatedButton.blue.textWhite.click(onTap: () {})
'Outline Button'.outlinedButton.icon(Icons.ac_unit).borderRed.border2.click(onTap: () {})
iconButton.icon(Icons.ac_unit).green.click(onTap: () {})
Icons.ac_unit.icon.redAccent.iconClick(onTap: () {})
```

### CheckBox et Radio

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

## Applications de démonstration

Tous les écrans de démonstration de [`example/`](example/) sont écrits avec flutter_tailwind (`cd example && flutter run`).

| Facebook | WeChat | Livraison de repas | Films |
|---|---|---|---|
| ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/facebook_01.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/wechat.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_food.jpg) | ![](https://raw.githubusercontent.com/fastcode555/flutter_tailwind/master/images/main_movie.jpg) |

## Documentation complémentaire

- [`doc/AI_REFERENCE.md`](doc/AI_REFERENCE.md) — la référence d'API qui fait foi : vocabulaire exact des tokens, correspondance entrée → terminateur, matrice builder → axes. **Vous écrivez du code avec un assistant IA ? Indiquez-lui ce fichier.**
- [`doc/getting-started.md`](doc/getting-started.md) — installation, utilisation minimale, adaptation à l'écran, couleur du thème
- [`doc/patterns/screen-adaptation.md`](doc/patterns/screen-adaptation.md) — configuration de `SizeAdapter`
- [`doc/patterns/spacing.md`](doc/patterns/spacing.md) — `spacing*` vs espaceurs manuels
- [`CHANGELOG.md`](CHANGELOG.md) — notes de version et migration v1 → v2

> Cette bibliothèque n'utilise **pas** `build_runner`. Les fichiers `.g.dart` sous `lib/src/` sont des fichiers `part` écrits à la main.

## Licence

[BSD-3-Clause](LICENSE)
