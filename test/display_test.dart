import 'dart:ui' as ui;
import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const hinge = ui.DisplayFeature(
    bounds: Rect.fromLTWH(390, 0, 20, 600),
    type: ui.DisplayFeatureType.hinge,
    state: ui.DisplayFeatureState.unknown);
const fold = ui.DisplayFeature(
    bounds: Rect.fromLTWH(0, 300, 800, 0),
    type: ui.DisplayFeatureType.fold,
    state: ui.DisplayFeatureState.postureHalfOpened);
const cutout = ui.DisplayFeature(
    bounds: Rect.fromLTWH(500, 0, 20, 15),
    type: ui.DisplayFeatureType.cutout,
    state: ui.DisplayFeatureState.unknown);
const flat = ui.DisplayFeature(
    bounds: Rect.fromLTWH(0, 300, 800, 0),
    type: ui.DisplayFeatureType.fold,
    state: ui.DisplayFeatureState.postureFlat);

Widget display(List<ui.DisplayFeature> features, FlexiPaneBuilder builder,
        {TextDirection direction = TextDirection.ltr}) =>
    Directionality(
        textDirection: direction,
        child: MediaQuery(
            data: MediaQueryData(
                size: const Size(800, 600),
                displayFeatures: features,
                padding: const EdgeInsets.fromLTRB(8, 15, 12, 0),
                viewInsets: const EdgeInsets.only(bottom: 180),
                systemGestureInsets: const EdgeInsets.symmetric(horizontal: 16),
                textScaler: const TextScaler.linear(2),
                devicePixelRatio: 2),
            child: FlexiConfig(
                designMinWidth: 390,
                mobilePortraitBreakpoint: 380,
                breakpointStrategy: FlexiBreakpointStrategy.widthOnly,
                child: FlexiDisplay(builder: builder))));

void main() {
  test('flat folds and cutouts do not split the window', () {
    expect(
        FlexiDisplay.panesOf(
            const MediaQueryData(
                size: Size(800, 600), displayFeatures: [flat, cutout]),
            TextDirection.rtl),
        [const Rect.fromLTWH(0, 0, 800, 600)]);
  });
  test('crossing barriers give disjoint panes in reading order', () {
    final bounds = FlexiDisplay.panesOf(
        const MediaQueryData(
            size: Size(800, 600), displayFeatures: [hinge, fold]),
        TextDirection.rtl);
    expect(bounds.map((r) => r.topLeft),
        const [Offset(410, 0), Offset.zero, Offset(410, 300), Offset(0, 300)]);
    expect(bounds.every((r) => r.size == const Size(390, 300)), isTrue);
  });
  for (final direction in TextDirection.values) {
    testWidgets('hinge clips and translates pane metrics in $direction',
        (t) async {
      final taps = <int>[];
      await t
          .pumpWidget(display([hinge, cutout], (context, index, count, bounds) {
        final media = MediaQuery.of(context);
        expect(count, 2);
        expect(media.size, const Size(390, 600));
        expect(context.flexi.screenSize, media.size);
        expect(context.flexi.isTablet, isTrue);
        expect(context.flexi.rw(20), 20);
        expect(context.flexi.devicePixelRatio, 2);
        expect(media.textScaler.scale(16), 32);
        final left = bounds.left == 0;
        expect(media.padding.horizontal, left ? 8 : 12);
        expect(media.systemGestureInsets.left, left ? 16 : 0);
        expect(media.displayFeatures.length, left ? 0 : 1);
        if (!left) expect(media.displayFeatures.single.bounds.left, 90);
        return GestureDetector(
            key: ValueKey(index),
            behavior: HitTestBehavior.opaque,
            onTap: () => taps.add(index),
            child: const SizedBox.expand());
      }, direction: direction));
      expect(t.getTopLeft(find.byKey(const ValueKey(0))).dx,
          direction == TextDirection.ltr ? 0 : 410);
      await t.tapAt(const Offset(400, 100));
      expect(taps, isEmpty);
      await t.tap(find.byKey(const ValueKey(1)));
      expect(taps, [1]);
    });
  }
  testWidgets('tabletop keyboard belongs to lower pane and unfolds cleanly',
      (t) async {
    Widget build(BuildContext c, int i, int count, Rect bounds) {
      expect(MediaQuery.viewInsetsOf(c).bottom, i == count - 1 ? 180 : 0);
      return SizedBox.expand(key: ValueKey(i));
    }

    await t.pumpWidget(display([fold], build));
    expect(t.getTopLeft(find.byKey(const ValueKey(1))), const Offset(0, 300));
    await t.pumpWidget(display([flat], build));
    expect(find.byKey(const ValueKey(1)), findsNothing);
    expect(t.getSize(find.byKey(const ValueKey(0))), const Size(800, 600));
  });
  testWidgets('independent window roots isolate sizes, DPR and rebuilds',
      (t) async {
    final counts = [0, 0];
    final children = List.generate(
        2,
        (i) => FlexiConfig(child: Builder(builder: (c) {
              counts[i]++;
              return Text('${Flexi.widthOf(c)} @ ${c.flexi.devicePixelRatio}',
                  textDirection: TextDirection.ltr);
            })));
    for (final w in [300.0, 900.0]) {
      await t.pumpWidget(Column(children: [
        MediaQuery(
            data: MediaQueryData(size: Size(w, 500)), child: children.first),
        MediaQuery(
            data:
                const MediaQueryData(size: Size(650, 600), devicePixelRatio: 3),
            child: children.last)
      ]));
      expect(find.text('$w @ 1.0'), findsOneWidget);
      expect(find.text('650.0 @ 3.0'), findsOneWidget);
    }
    expect(counts, [2, 1]);
  });
}
