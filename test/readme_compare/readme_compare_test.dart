// Generates the "native Flutter vs flutter_tailwind" comparison images used by
// the README files (images/compare/*.png).
//
//   tool/gen_readme_compare.sh          # or:
//   flutter test --tags readme test/readme_compare
//
// For every scenario in scenarios.dart it
//   1. renders the native widget and the flutter_tailwind widget,
//   2. asserts that both paint byte-for-byte identical pixels,
//   3. composes code + rendered output into one PNG.
//
// The code shown in the image is cut from scenarios.dart (`#region` blocks),
// so the picture can never drift from the code that was actually rendered.
//
// Local-only: it loads Roboto + MaterialIcons from the Flutter SDK cache and a
// monospace font from the host OS, so the output is not meant for CI goldens.
@Tags(['readme'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tailwind/flutter_tailwind.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scenarios.dart';

const _outDir = 'images/compare';
const _scenarioFile = 'test/readme_compare/scenarios.dart';
const _canvasWidth = 1280.0;
const _pixelRatio = 2.0;
const _monoFamily = 'CompareMono';

void main() {
  late Map<String, String> regions;

  setUpAll(() async {
    await _loadFonts();
    regions = _readRegions(File(_scenarioFile).readAsStringSync());
    Directory(_outDir).createSync(recursive: true);
  });

  final summary = <Map<String, Object>>[];

  for (final scenario in scenarios) {
    testWidgets('compare ${scenario.id}', (tester) async {
      final nativeCode = regions['${scenario.id}.native']!;
      final tailwindCode = regions['${scenario.id}.tailwind']!;
      final nativeStats = _CodeStats.of(nativeCode);
      final tailwindStats = _CodeStats.of(tailwindCode);

      tester.view.physicalSize = const Size(_canvasWidth, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final cardKey = GlobalKey();
      final nativeKey = GlobalKey();
      final tailwindKey = GlobalKey();

      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
        home: Material(
          color: const Color(0xFFE9ECF3),
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: cardKey,
              child: _ComparisonCard(
                index: scenarios.indexOf(scenario) + 1,
                scenario: scenario,
                nativeCode: nativeCode,
                tailwindCode: tailwindCode,
                nativeStats: nativeStats,
                tailwindStats: tailwindStats,
                nativeKey: nativeKey,
                tailwindKey: tailwindKey,
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      // 1. The two renders must be identical, pixel for pixel.
      final nativePixels = await _rawPixels(tester, nativeKey);
      final tailwindPixels = await _rawPixels(tester, tailwindKey);
      expect(nativePixels.length, tailwindPixels.length, reason: '${scenario.id}: preview sizes differ');
      expect(_firstDiff(nativePixels, tailwindPixels), -1, reason: '${scenario.id}: renders differ');

      // 2. Write the composed comparison image.
      final png = await _png(tester, cardKey);
      File('$_outDir/${scenario.id}.png').writeAsBytesSync(png);

      summary.add({
        'id': scenario.id,
        'title': scenario.title,
        'nativeLines': nativeStats.lines,
        'nativeChars': nativeStats.chars,
        'tailwindLines': tailwindStats.lines,
        'tailwindChars': tailwindStats.chars,
        'charsSaved': '${nativeStats.savedPercent(tailwindStats)}%',
      });
    });
  }

  tearDownAll(() {
    File('$_outDir/summary.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(summary));
  });
}

// ----------------------------------------------------------------- the card

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({
    required this.index,
    required this.scenario,
    required this.nativeCode,
    required this.tailwindCode,
    required this.nativeStats,
    required this.tailwindStats,
    required this.nativeKey,
    required this.tailwindKey,
  });

  final int index;
  final Scenario scenario;
  final String nativeCode;
  final String tailwindCode;
  final _CodeStats nativeStats;
  final _CodeStats tailwindStats;
  final GlobalKey nativeKey;
  final GlobalKey tailwindKey;

  static const _panelGap = 32.0;
  static const _outerPadding = 40.0;
  static const _codePadding = 20.0;

  @override
  Widget build(BuildContext context) {
    final panelWidth = (_canvasWidth - _outerPadding * 2 - _panelGap) / 2;
    // Measure the widest code line at 13px and shrink the font so nothing is clipped.
    const baseFont = 13.0;
    final painter = TextPainter(
      text: TextSpan(text: '$nativeCode\n$tailwindCode', style: const TextStyle(fontFamily: _monoFamily, fontSize: baseFont)),
      textDirection: TextDirection.ltr,
    )..layout();
    final available = panelWidth - _codePadding * 2 - 4;
    final codeFont = painter.width <= available ? baseFont : (baseFont * available / painter.width).floorToDouble().clamp(8.0, baseFont);
    painter.dispose();

    return container.w(_canvasWidth).p40.color(const Color(0xFFF5F6FA)).child(
          column.crossStart.min.children([
            _header(),
            container.h28.mk,
            IntrinsicHeight(
              child: row.crossStretch.spacing(_panelGap).children([
                _panel(
                  label: 'Flutter (native)',
                  accent: const Color(0xFF64748B),
                  code: nativeCode,
                  stats: nativeStats,
                  previewKey: nativeKey,
                  preview: scenario.native(),
                  codeFont: codeFont,
                ),
                _panel(
                  label: 'flutter_tailwind',
                  accent: const Color(0xFF4F46E5),
                  code: tailwindCode,
                  stats: tailwindStats,
                  previewKey: tailwindKey,
                  preview: scenario.tailwind(),
                  codeFont: codeFont,
                ),
              ]),
            ),
            container.h24.mk,
            row.spacing8.children([
              Icons.verified.icon.color(const Color(0xFF16A34A)).s18.mk,
              'Both sides were rendered in a Flutter widget test and compared byte-for-byte: the output is pixel-identical.'
                  .text
                  .f13
                  .color(const Color(0xFF15803D))
                  .mk,
            ]),
          ]),
        );
  }

  Widget _header() {
    final saved = nativeStats.savedPercent(tailwindStats);
    return row.spacing16.children([
      container.s44.rounded12.color(const Color(0xFF4F46E5)).center.child(
            index.toString().padLeft(2, '0').text.f18.bold.white.mk,
          ),
      column.crossStart.expanded.spacing4.children([
        scenario.title.text.f24.bold.color(const Color(0xFF0F172A)).mk,
        scenario.subtitle.text.f15.color(const Color(0xFF64748B)).mk,
      ]),
      container.ph16.pv8.rounded(20).color(const Color(0xFFDCFCE7)).child(
            '−$saved% characters'.text.f16.bold.color(const Color(0xFF15803D)).mk,
          ),
    ]);
  }

  Widget _panel({
    required String label,
    required Color accent,
    required String code,
    required _CodeStats stats,
    required GlobalKey previewKey,
    required Widget preview,
    required double codeFont,
  }) {
    return column.crossStretch.expanded.children([
      row.spacing8.children([
        container.s10.circle.color(accent).mk,
        label.text.f16.bold.color(accent).mk,
        const Spacer(),
        '${stats.lines} lines · ${stats.chars} chars'.text.f13.color(const Color(0xFF94A3B8)).mk,
      ]),
      container.h12.mk,
      container.expanded.p(_codePadding).rounded12.color(const Color(0xFF1E1E2E)).align(Alignment.topLeft).child(
            Text.rich(
              _highlight(code),
              softWrap: false,
              style: TextStyle(fontFamily: _monoFamily, fontSize: codeFont, height: 1.55, color: const Color(0xFFCDD6F4)),
            ),
          ),
      container.h20.mk,
      'RENDERED OUTPUT'.text.f11.bold.color(const Color(0xFF94A3B8)).mk,
      container.h8.mk,
      container.rounded12.color(const Color(0xFFE2E6EE)).p24.child(
            RepaintBoundary(
              key: previewKey,
              child: Align(alignment: Alignment.topLeft, child: preview),
            ),
          ),
    ]);
  }
}

// -------------------------------------------------------- syntax highlighting

final _tokenPattern = RegExp(
  r'(?<comment>//.*)'
  r"|(?<string>'(?:\\.|[^'\\])*')"
  r'|(?<keyword>\b(?:final|for|in|const|return|true|false|null|var)\b)'
  r'|(?<number>\b\d+(?:\.\d+)?\b)'
  r'|(?<klass>\b[A-Z]\w*)'
  r'|(?<named>\b[a-z]\w*(?=:))'
  r'|(?<member>(?<=\.)[a-z_$]\w*)',
);

const _tokenColors = {
  'comment': Color(0xFF6C7086),
  'string': Color(0xFFA6E3A1),
  'keyword': Color(0xFFCBA6F7),
  'number': Color(0xFFFAB387),
  'klass': Color(0xFFF9E2AF),
  'named': Color(0xFF94E2D5),
  'member': Color(0xFF89B4FA),
};

TextSpan _highlight(String code) {
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in _tokenPattern.allMatches(code)) {
    if (m.start > last) spans.add(TextSpan(text: code.substring(last, m.start)));
    final group = _tokenColors.keys.firstWhere((g) => m.namedGroup(g) != null);
    spans.add(TextSpan(text: m[0], style: TextStyle(color: _tokenColors[group])));
    last = m.end;
  }
  if (last < code.length) spans.add(TextSpan(text: code.substring(last)));
  return TextSpan(children: spans);
}

// -------------------------------------------------------------------- utils

class _CodeStats {
  const _CodeStats(this.lines, this.chars);

  factory _CodeStats.of(String code) => _CodeStats(
        code.split('\n').where((l) => l.trim().isNotEmpty).length,
        code.replaceAll(RegExp(r'\s'), '').length,
      );

  final int lines;
  final int chars;

  int savedPercent(_CodeStats other) => ((1 - other.chars / chars) * 100).round();
}

/// Cuts every `// #region <id>` … `// #endregion` block out of [source] and
/// strips the common indentation.
Map<String, String> _readRegions(String source) {
  final result = <String, String>{};
  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final start = RegExp(r'^\s*// #region (\S+)').firstMatch(lines[i]);
    if (start == null) continue;
    final body = <String>[];
    for (i++; !lines[i].trim().startsWith('// #endregion'); i++) {
      body.add(lines[i]);
    }
    final indent = body.where((l) => l.trim().isNotEmpty).map((l) => l.length - l.trimLeft().length).reduce((a, b) => a < b ? a : b);
    result[start[1]!] = body.map((l) => l.length >= indent ? l.substring(indent) : l.trimLeft()).join('\n');
  }
  return result;
}

Future<Uint8List> _rawPixels(WidgetTester tester, GlobalKey key) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

Future<Uint8List> _png(WidgetTester tester, GlobalKey key) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

int _firstDiff(Uint8List a, Uint8List b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return i;
  }
  return -1;
}

Future<void> _loadFonts() async {
  final flutterRoot = _flutterRoot();
  final materialFonts = '$flutterRoot/bin/cache/artifacts/material_fonts';

  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final file = File(path);
      if (!file.existsSync()) throw StateError('Font not found: $path');
      loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await loader.load();
  }

  await load('Roboto', [
    for (final w in ['Regular', 'Medium', 'Bold', 'Light', 'Black']) '$materialFonts/Roboto-$w.ttf',
  ]);
  await load('MaterialIcons', ['$materialFonts/MaterialIcons-Regular.otf']);

  const monoCandidates = [
    '/System/Library/Fonts/SFNSMono.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',
    'C:/Windows/Fonts/consola.ttf',
  ];
  final mono = monoCandidates.firstWhere((p) => File(p).existsSync(), orElse: () => throw StateError('No monospace font found'));
  await load(_monoFamily, [mono]);
}

String _flutterRoot() {
  final fromEnv = Platform.environment['FLUTTER_ROOT'];
  if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
  // flutter_tester lives at <root>/bin/cache/artifacts/engine/<platform>/flutter_tester
  final exe = File(Platform.resolvedExecutable).absolute.path;
  final idx = exe.indexOf('/bin/cache/');
  if (idx > 0) return exe.substring(0, idx);
  throw StateError('Cannot locate the Flutter SDK; set FLUTTER_ROOT.');
}
