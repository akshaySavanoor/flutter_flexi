// Flutter 3.16 exposes Material widgets through this import.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flexi_ui/flexi_ui.dart';

Widget window(Size size, Widget child, {bool reduced = false}) => MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: reduced),
    child: Directionality(textDirection: TextDirection.ltr, child: child));

void main() {
  for (final implicit in [true, false]) {
    testWidgets(
        'read never subscribes and watch always subscribes with implicit=$implicit',
        (t) async {
      final widths = <double>[], heights = <double>[], snapshots = <Size>[];
      var reads = 0;
      late double Function() latest;
      final app = FlexiConfig(
          allowImplicitRebuilds: implicit,
          child: Column(children: [
            Builder(builder: (c) {
              reads++;
              latest = () => Flexi.read(c).screenWidth;
              latest();
              return const SizedBox();
            }),
            Builder(builder: (c) {
              final d = Flexi.watch(c);
              snapshots.add(Size(d.screenWidth, d.screenHeight));
              return const SizedBox();
            }),
            Builder(builder: (c) {
              widths.add(Flexi.widthOf(c));
              return const SizedBox();
            }),
            Builder(builder: (c) {
              heights.add(Flexi.heightOf(c));
              return const SizedBox();
            }),
          ]));
      const sizes = [Size(350, 600), Size(350, 700), Size(500, 700)];
      for (final size in sizes) {
        await t.pumpWidget(window(size, app));
        expect(latest(), size.width);
      }
      expect(reads, 1);
      expect(snapshots, sizes);
      expect(widths, [350, 500]);
      expect(heights, [600, 700]);
    });
  }
  testWidgets(
      'switching strategy updates portrait navigation even when tier stays tablet',
      (t) async {
    const nav = FlexiAdaptiveNav(
        mobile: Text('mobile'),
        tablet: Text('tablet'),
        desktop: Text('desktop'));
    for (final strategy in FlexiBreakpointStrategy.values) {
      await t.pumpWidget(window(const Size(800, 1200),
          FlexiConfig(breakpointStrategy: strategy, child: nav)));
      expect(
          find.text(strategy == FlexiBreakpointStrategy.widthOnly
              ? 'tablet'
              : 'mobile'),
          findsOneWidget);
    }
  });
  testWidgets(
      'width-only cutoffs agree across layout, navigation, tokens and device flags',
      (t) async {
    const layout = FlexiLayout(
        mobile: Text('phone'), tablet: Text('tablet'), desktop: Text('wide'));
    const nav = FlexiAdaptiveNav(
        mobile: Text('phone'), tablet: Text('tablet'), desktop: Text('wide'));
    final app = FlexiConfig(
        breakpointStrategy: FlexiBreakpointStrategy.widthOnly,
        mobilePortraitBreakpoint: 500,
        tabletLandscapeBreakpoint: 900,
        child: Column(children: [
          layout,
          nav,
          Builder(builder: (c) {
            final current = Flexi.watch(c).deviceTypeConfig;
            final tier = const BreakpointValue(
                    mobile: 'phone', tablet: 'tablet', desktop: 'wide')
                .resolve(c);
            expect(current.isDesktop, c.flexi.isDesktop);
            expect(current.isTablet, c.flexi.isTablet);
            expect(current.isMobileLandscape || current.isMobilePortrait,
                c.flexi.isMobile);
            return Text(tier);
          })
        ]));
    for (final h in [320.0, 1400.0]) {
      for (final w in [499.0, 500.0, 899.0, 900.0]) {
        await t.pumpWidget(window(Size(w, h), app));
        expect(
            find.text(w < 500
                ? 'phone'
                : w < 900
                    ? 'tablet'
                    : 'wide'),
            findsNWidgets(3));
      }
    }
  });
  testWidgets('nested helpers respect panel dimensions and local card targets',
      (t) async {
    await t.pumpWidget(window(
        const Size(1200, 800),
        FlexiConfig(
            child: Center(
                child: SizedBox(
                    width: 360,
                    height: 480,
                    child: FlexiConfig(
                        useParentConstraints: true,
                        child: Center(
                            child: SizedBox(
                                width: 150,
                                height: 100,
                                child:
                                    ResponsiveCard(child: Builder(builder: (c) {
                                  final f = c.flexi;
                                  expect(Flexi.read(c).screenWidth, 360);
                                  expect(f.w(.5), 180);
                                  expect(f.h(.5), 240);
                                  expect(f.rw(20), 20);
                                  expect(f.rh(20), 20);
                                  expect(f.fw(20), 10);
                                  expect(f.fh(20), 5);
                                  expect(f.fs(20), 5);
                                  expect(f.aw(8, 24), 8);
                                  expect(f.ah(10, 40), 10);
                                  return const SizedBox();
                                }))))))))));
  });
  testWidgets('motion follows live accessibility changes', (t) async {
    final durations = <List<int>>[];
    final app = FlexiConfig(child: Builder(builder: (c) {
      durations.add([
        FlexiMotion.durationShort(c).inMilliseconds,
        FlexiMotion.durationMedium(c).inMilliseconds,
        FlexiMotion.durationLong(c).inMilliseconds
      ]);
      return const SizedBox();
    }));
    for (final reduced in [false, true, false]) {
      await t.pumpWidget(window(const Size(400, 700), app, reduced: reduced));
    }
    expect(durations, [
      [150, 250, 400],
      [0, 0, 0],
      [150, 250, 400]
    ]);
  });
  for (final keep in [false, true]) {
    testWidgets('visibility keeps draft only when maintainState=$keep',
        (t) async {
      final app = FlexiConfig(
          useParentConstraints: true,
          child: FlexiVisibility(
              maintainState: keep, mobile: false, child: const TextField()));
      Widget panel(double width) => MaterialApp(
          home:
              Scaffold(body: SizedBox(width: width, height: 500, child: app)));
      await t.pumpWidget(panel(800));
      await t.enterText(find.byType(TextField), 'draft');
      await t.pumpWidget(panel(320));
      await t.pump();
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextField, skipOffstage: false),
          keep ? findsOneWidget : findsNothing);
      if (keep) {
        final c = t.element(find.byType(TextField, skipOffstage: false));
        // TickerMode.valuesOf is unavailable on Flutter 3.16.
        // ignore: deprecated_member_use
        expect(TickerMode.of(c), isFalse);
        expect(
            t
                .widget<EditableText>(
                    find.byType(EditableText, skipOffstage: false))
                .focusNode
                .hasFocus,
            isFalse);
      }
      await t.pumpWidget(panel(800));
      expect(find.text('draft'), keep ? findsOneWidget : findsNothing);
    });
  }
  testWidgets('missing provider errors include a repair hint', (t) async {
    await t.pumpWidget(Builder(builder: (c) {
      for (final call in <Object Function()>[
        () => Flexi.read(c),
        () => Flexi.watch(c),
        () => c.flexi.rw(12),
        () => FlexiSpacing.m(c),
        () => FlexiIconSize.s(c),
        () => FlexiTextStyles.body(c)
      ]) {
        expect(
            call,
            throwsA(isA<FlutterError>().having(
                (e) => e.toString(), 'hint', contains('Wrap the app'))));
      }
      return const SizedBox();
    }));
  });
  testWidgets('configuration errors identify invalid inputs', (t) async {
    await t.pumpWidget(
        const FlexiConfig(designMaxWidth: double.infinity, child: SizedBox()));
    expect(t.takeException().toString(), contains('designMaxWidth'));
    await t.pumpWidget(
        const FlexiConfig(mobilePortraitBreakpoint: 800, child: SizedBox()));
    expect(t.takeException().toString(), contains('mobileLandscapeBreakpoint'));
  });
}
