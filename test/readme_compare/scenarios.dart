// Side-by-side scenarios rendered into images/compare/*.png by
// readme_compare_test.dart.
//
// The text between `// #region <id>` and `// #endregion` is cut out of this
// file and printed into the comparison image verbatim, so what the README
// shows is exactly the code that was rendered. Each native/tailwind pair must
// paint pixel-identical output, or the generator test fails.
//
// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:flutter_tailwind/flutter_tailwind.dart';

class Scenario {
  const Scenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.native,
    required this.tailwind,
  });

  final String id;
  final String title;
  final String subtitle;
  final Widget Function() native;
  final Widget Function() tailwind;
}

const _tags = ['Flutter', 'Dart', 'Tailwind', 'UI', 'Open Source'];

void _onTap() {}

final scenarios = <Scenario>[
  Scenario(
    id: '01_text',
    title: 'Text styles',
    subtitle: 'Font size, weight, color and decoration as chained tokens',
    native: _textNative,
    tailwind: _textTailwind,
  ),
  Scenario(
    id: '02_card',
    title: 'Card container',
    subtitle: 'Padding, radius, border and a Tailwind-style shadow preset',
    native: _cardNative,
    tailwind: _cardTailwind,
  ),
  Scenario(
    id: '03_list_tile',
    title: 'List tile',
    subtitle: 'Row / Column take color, padding and spacing directly',
    native: _tileNative,
    tailwind: _tileTailwind,
  ),
  Scenario(
    id: '04_tags',
    title: 'Tag chips',
    subtitle: 'Wrap with uniform spacing and pill-shaped chips',
    native: _tagsNative,
    tailwind: _tagsTailwind,
  ),
  Scenario(
    id: '05_button',
    title: 'Gradient button',
    subtitle: 'Gradient, rounded, shadow, icon + label, tap handler',
    native: _buttonNative,
    tailwind: _buttonTailwind,
  ),
  Scenario(
    id: '06_order_card',
    title: 'Real-world: order card',
    subtitle: 'A complete component combining everything above',
    native: _orderNative,
    tailwind: _orderTailwind,
  ),
];

// ---------------------------------------------------------------- 01 text

Widget _textNative() {
  return
      // #region 01_text.native
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, Tailwind',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Style widgets like CSS utility classes',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Was €99, now €59',
            style: TextStyle(
              fontSize: 14,
              color: Colors.red,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      )
      // #endregion
      ;
}

Widget _textTailwind() {
  return
      // #region 01_text.tailwind
      column.crossStart.spacing8.children([
        'Hello, Tailwind'.text.f24.bold.indigo.mk,
        'Style widgets like CSS utility classes'.text.f14.grey600.mk,
        'Was €99, now €59'.text.f14.red.lineThrough.mk,
      ])
      // #endregion
      ;
}

// ---------------------------------------------------------------- 02 card

Widget _cardNative() {
  return
      // #region 02_card.native
      Container(
        width: 260,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 4),
              blurRadius: 6,
              spreadRadius: -1,
            ),
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 2),
              blurRadius: 4,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Text(
          'A card with border and shadow',
          style: TextStyle(fontSize: 16),
        ),
      )
      // #endregion
      ;
}

Widget _cardTailwind() {
  return
      // #region 02_card.tailwind
      container.w260.p16.white.rounded12
          .border1.borderGrey200.shadowMd
          .child('A card with border and shadow'.text.f16.mk)
      // #endregion
      ;
}

// ---------------------------------------------------------------- 03 tile

Widget _tileNative() {
  return
      // #region 03_list_tile.native
      Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person, size: 24, color: Colors.blue),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ada Lovelace',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Flutter developer',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),
            Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
          ],
        ),
      )
      // #endregion
      ;
}

Widget _tileTailwind() {
  return
      // #region 03_list_tile.tailwind
      row.white.ph16.pv12.spacing12.children([
        container.s44.circle.blue50.center
            .child(Icons.person.icon.blue.s24.mk),
        column.crossStart.expanded.spacing4.children([
          'Ada Lovelace'.text.f16.semibold.mk,
          'Flutter developer'.text.f13.grey600.mk,
        ]),
        Icons.chevron_right.icon.grey400.s20.mk,
      ])
      // #endregion
      ;
}

// ---------------------------------------------------------------- 04 tags

Widget _tagsNative() {
  const tags = _tags;
  return
      // #region 04_tags.native
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tag in tags)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.indigo[50],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                tag,
                style: TextStyle(fontSize: 13, color: Colors.indigo),
              ),
            ),
        ],
      )
      // #endregion
      ;
}

Widget _tagsTailwind() {
  const tags = _tags;
  return
      // #region 04_tags.tailwind
      wrap.spacing8.runSpacing8.children([
        for (final tag in tags)
          container.ph12.pv6.indigo50.rounded16
              .child(tag.text.f13.indigo.mk),
      ])
      // #endregion
      ;
}

// ---------------------------------------------------------------- 05 button

Widget _buttonNative() {
  const onTap = _onTap;
  return
      // #region 05_button.native
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: EdgeInsets.symmetric(horizontal: 24),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.purple],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 10),
                blurRadius: 15,
                spreadRadius: -3,
              ),
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 4),
                blurRadius: 6,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.rocket_launch, size: 20, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Get started',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      )
      // #endregion
      ;
}

Widget _buttonTailwind() {
  const onTap = _onTap;
  return
      // #region 05_button.tailwind
      container.h48.ph24.center.rounded24.shadowLg
          .gradient(LinearGradient(colors: [Colors.indigo, Colors.purple]))
          .child(row.min.spacing8.children([
            Icons.rocket_launch.icon.white.s20.mk,
            'Get started'.text.f16.bold.white.mk,
          ]))
          .click(onTap: onTap)
      // #endregion
      ;
}

// ---------------------------------------------------------------- 06 order

Widget _orderNative() {
  const onTap = _onTap;
  return
      // #region 06_order_card.native
      Container(
        width: 320,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 10),
              blurRadius: 15,
              spreadRadius: -3,
            ),
            BoxShadow(
              color: Color(0x1A000000),
              offset: Offset(0, 4),
              blurRadius: 6,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #20261222',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Paid',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.local_cafe, size: 28, color: Colors.orange),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Flat White × 2',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Oat milk · Less sugar',
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  '€9.80',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(height: 1, color: Colors.grey[200]),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Arrives in 25 min',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                GestureDetector(
                  onTap: onTap,
                  child: Text(
                    'Track order',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      )
      // #endregion
      ;
}

Widget _orderTailwind() {
  const onTap = _onTap;
  return
      // #region 06_order_card.tailwind
      container.w320.p16.white.rounded16.shadowLg.child(
        column.crossStart.spacing12.children([
          row.spaceBetween.children([
            'Order #20261222'.text.f14.grey600.mk,
            container.ph8.pv4.green50.rounded8
                .child('Paid'.text.f12.semibold.green700.mk),
          ]),
          row.spacing12.children([
            container.s56.rounded12.orange50.center
                .child(Icons.local_cafe.icon.orange.s28.mk),
            column.crossStart.expanded.spacing4.children([
              'Flat White × 2'.text.f16.bold.mk,
              'Oat milk · Less sugar'.text.f13.grey500.mk,
            ]),
            '€9.80'.text.f18.bold.indigo.mk,
          ]),
          container.h1.grey200.mk,
          row.spaceBetween.children([
            'Arrives in 25 min'.text.f13.grey600.mk,
            'Track order'.text.f13.semibold.indigo.mk.click(onTap: onTap),
          ]),
        ]),
      )
      // #endregion
      ;
}
