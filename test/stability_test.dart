// Flutter 3.16 provides Material widgets through this import.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flexi_ui/flexi_ui.dart';

void main() {
  testWidgets('text clamp preserves input', (t) async {
    Widget at(double scale) => MaterialApp(
        home: Scaffold(
            body: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: const FlexiTextClamp(child: TextField()))));
    await t.pumpWidget(at(1));
    await t.enterText(find.byType(TextField), 'draft');
    await t.pumpWidget(at(2));
    expect(find.text('draft'), findsOneWidget);
    await t.pumpWidget(at(1));
    expect(find.text('draft'), findsOneWidget);
  });
  testWidgets('RTL preserved', (t) async {
    const key = ValueKey('child');
    await t.pumpWidget(const Directionality(
        textDirection: TextDirection.rtl,
        child: FlexiConfig(
            showDebugOverlay: true, child: SizedBox.expand(key: key))));
    expect(Directionality.of(t.element(find.byKey(key))), TextDirection.rtl);
  });
  testWidgets('primary scroll positions', (t) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    await t.pumpWidget(MaterialApp(
        home: PrimaryScrollController(
            controller: c,
            child: ListView(primary: true, children: const [
              FlexiGrid(minItemWidth: 100, children: [SizedBox()]),
              SizedBox(height: 1200)
            ]))));
    expect(c.positions.length, 1);
  });
  testWidgets('fluid continuity', (t) async {
    final sizes = <double>[];
    for (final w in [699.99, 700.0]) {
      await t.pumpWidget(MediaQuery(
          data: MediaQueryData(size: Size(w, 800)),
          child: FlexiConfig(
              designMaxWidth: 700,
              child: Builder(builder: (c) {
                sizes.add(FlexiSpacing.m(c));
                return const SizedBox();
              }))));
    }
    expect((sizes.last - sizes.first).abs(), lessThan(.01));
  });
  testWidgets('equivalent spacing config', (t) async {
    var builds = 0;
    final child = Builder(builder: (c) {
      builds++;
      c.flexi.screenWidth;
      return const SizedBox();
    });
    const s = FlexiSpacingConfig.defaultConfig;
    for (var i = 0; i < 5; i++) {
      await t.pumpWidget(FlexiConfig(
          spacing: FlexiSpacingConfig(
              xs: s.xs,
              s: s.s,
              m: const FlexiFluid3(mobile: 16, tablet: 20, desktop: 24),
              l: s.l,
              xl: s.xl,
              xxl: s.xxl),
          child: child));
    }
    expect(builds, 1);
  });
  testWidgets('dialog grid', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: AlertDialog(
            content: FlexiGrid(minItemWidth: 100, children: [SizedBox()]))));
    expect(t.takeException(), isNull);
  });
  testWidgets('desktop overlay scale', (t) async {
    late double ratio;
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(1440, 1024)),
        child: FlexiConfig(
            targetDevice: TargetDeviceType.desktop,
            showDebugOverlay: true,
            child: Builder(builder: (c) {
              ratio = 1.rw(c);
              return const SizedBox.expand();
            }))));
    expect(ratio, 1);
    expect(find.text(ratio.toStringAsFixed(2)), findsNWidgets(2));
  });
  testWidgets('fractional width midpoint', (t) async {
    late double v;
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(360.25, 800)),
        child: FlexiConfig(
            designMaxWidth: 360.5,
            child: Builder(builder: (c) {
              v = 0.aw(100, c);
              return const SizedBox();
            }))));
    expect(v, 50);
  });
  testWidgets('nested safe area', (t) async {
    late double width;
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(
            size: Size(800, 600), padding: EdgeInsets.only(left: 40)),
        child: Center(
            child: SizedBox.square(
                dimension: 200,
                child: FlexiConfig(
                    useParentConstraints: true,
                    child: Builder(builder: (c) {
                      width = 100 *
                          Flexi.of(c, aspect: FlexiAspect.width)
                              .safeBlockHorizontal;
                      return const SizedBox();
                    }))))));
    expect(width, 200);
  });

  testWidgets('panel spans window height and can override edge insets',
      (t) async {
    final sizes = <Size>[];
    final child = Builder(builder: (context) {
      final data = FlexiConfig.of(context).data;
      sizes.add(
          Size(data.safeBlockHorizontal * 100, data.safeBlockVertical * 100));
      return const SizedBox.expand();
    });
    for (final padding in [null, const EdgeInsets.only(left: 10, top: 20)]) {
      await t.pumpWidget(MediaQuery(
          data: const MediaQueryData(
              size: Size(800, 600),
              padding: EdgeInsets.only(left: 40, top: 20)),
          child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                  width: 200,
                  height: 600,
                  child: FlexiConfig(
                      useParentConstraints: true,
                      safePadding: padding,
                      child: child)))));
    }
    expect(sizes, const [Size(200, 580), Size(190, 580)]);
  });

  testWidgets('fluid interpolation handles a middle anchor below the range',
      (t) async {
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(900, 600)),
        child: FlexiConfig(
            designMinWidth: 800,
            designMaxWidth: 1000,
            child: Builder(builder: (c) {
              expect(
                  const FlexiFluid3(mobile: 10, tablet: 15, desktop: 30)
                      .resolve(c),
                  20);
              return const SizedBox();
            }))));
  });

  testWidgets('updated tokens still notify existing consumers', (t) async {
    final values = <double>[];
    final child = Builder(builder: (context) {
      values.add(FlexiIconSize.m(context));
      return const SizedBox();
    });
    const icons = FlexiIconConfig.defaultConfig;
    for (final size in [20.0, 20.0, 30.0]) {
      await t.pumpWidget(MediaQuery(
          data: const MediaQueryData(size: Size(360, 640)),
          child: FlexiConfig(
              icons: FlexiIconConfig(
                  s: icons.s,
                  m: FlexiFluid3(mobile: size, tablet: 32, desktop: 36),
                  l: icons.l),
              child: child)));
    }
    expect(values, [20, 30]);
  });
}
