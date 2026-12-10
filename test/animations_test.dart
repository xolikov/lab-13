import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

Widget app(Widget home) => MaterialApp(home: home);

void main() {
  // Part 2: implicit and tween
  testWidgets('AnimatedContainer grows from 100 to 220', (tester) async {
    await tester.pumpWidget(app(const ImplicitDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final mid = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(mid, greaterThan(100));
    expect(mid, lessThan(220));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
  });

  testWidgets('AnimatedOpacity reaches 1.0', (tester) async {
    await tester.pumpWidget(app(const ImplicitDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final fade = tester.widget<FadeTransition>(
      find.descendant(of: find.byType(AnimatedOpacity), matching: find.byType(FadeTransition)),
    );
    expect(fade.opacity.value, 1.0);
  });

  // Part 3: explicit and staggered
  testWidgets('Explicit demo is at 50 % after one second', (tester) async {
    await tester.pumpWidget(app(const ExplicitDemo()));
    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('Staggered box ends 200 wide', (tester) async {
    await tester.pumpWidget(app(const StaggeredDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('stagger-box'))).width, 200);
  });

  // Part 4: list and Hero
  testWidgets('Animated list adds and removes an item', (tester) async {
    await tester.pumpWidget(app(const AnimatedListDemo()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);
    final tile = find.ancestor(of: find.text('Item 4'), matching: find.byType(ListTile));
    await tester.tap(find.descendant(of: tile, matching: find.byType(IconButton)));
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('Hero opens the detail page', (tester) async {
    await tester.pumpWidget(app(const HeroDemo()));
    await tester.tap(find.text('Box 0'));
    await tester.pumpAndSettle();
    expect(find.text('box-0'), findsOneWidget);
  });

  // Part 5: custom
  test('RingPainter repaints only when the sweep changes', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo paints a WavePainter', (tester) async {
    await tester.pumpWidget(app(const CustomDemo()));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(
      find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
      findsOneWidget,
    );
  });
}
