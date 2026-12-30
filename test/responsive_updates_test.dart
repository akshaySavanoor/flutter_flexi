import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('100 height updates skip 50 stable width-based icon consumers',
      (tester) async {
    var builds = 0;
    final child = FlexiConfig(
        child: Column(
      children: List.generate(
          50,
          (_) => Builder(builder: (context) {
                FlexiIconSize.m(context);
                builds++;
                return const SizedBox.shrink();
              })),
    ));
    for (var i = 0; i <= 100; i++) {
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: Size(800, 600.0 + i)),
        child: child,
      ));
    }
    expect(builds, 50);
  });

  testWidgets('tablet navigation tracks rotation within the same breakpoint',
      (tester) async {
    const child = FlexiConfig(
        child: FlexiAdaptiveNav(
      mobile: SizedBox(key: ValueKey('portrait')),
      desktop: SizedBox(key: ValueKey('wide')),
    ));
    await tester.pumpWidget(const MediaQuery(
        data: MediaQueryData(size: Size(800, 600)), child: child));
    expect(find.byKey(const ValueKey('wide')), findsOneWidget);
    await tester.pumpWidget(const MediaQuery(
        data: MediaQueryData(size: Size(800, 1000)), child: child));
    expect(find.byKey(const ValueKey('portrait')), findsOneWidget);
  });
  testWidgets('height-only resize updates orientation and skips icon consumers',
      (tester) async {
    final orientations = <Orientation>[];
    var iconBuilds = 0;
    final child = FlexiConfig(
        child: Column(children: [
      Builder(builder: (context) {
        orientations.add(context.flexi.orientation);
        return const SizedBox();
      }),
      Builder(builder: (context) {
        FlexiIconSize.m(context);
        iconBuilds++;
        return const SizedBox();
      }),
    ]));
    for (final height in [600.0, 1000.0]) {
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: Size(800, height)),
        child: child,
      ));
    }
    expect(orientations, [Orientation.landscape, Orientation.portrait]);
    expect(iconBuilds, 1);
  });

  testWidgets('design dimensions refresh scaling on a fixed screen',
      (tester) async {
    final sizes = <Size>[];
    final child = Builder(builder: (context) {
      sizes.add(Size(10.rw(context), 10.rh(context)));
      return const SizedBox();
    });
    for (final factor in [1.0, 2.0]) {
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: FlexiConfig(
            designMinWidth: 400 * factor,
            designMinHeight: 300 * factor,
            child: child),
      ));
    }
    expect(sizes, const [Size(20, 20), Size(10, 10)]);
  });

  testWidgets('safe blocks follow padding changes', (tester) async {
    final values = <double>[];
    final child = FlexiConfig(child: Builder(builder: (context) {
      values.add(
          Flexi.of(context, aspect: FlexiAspect.width).safeBlockHorizontal);
      return const SizedBox();
    }));
    for (final left in [0.0, 100.0]) {
      await tester.pumpWidget(MediaQuery(
          data: MediaQueryData(
              size: const Size(800, 600), padding: EdgeInsets.only(left: left)),
          child: child));
    }
    expect(values, [8, 7]);
  });

  testWidgets('card target changes refresh both axes', (tester) async {
    final sizes = <Size>[];
    final child = Builder(builder: (context) {
      sizes.add(Size(10.fw(context), 10.fh(context)));
      return const SizedBox();
    });
    for (final factor in [1.0, 2.0]) {
      await tester.pumpWidget(ResponsiveLayout(
          targetWidth: 400 * factor, targetHeight: 300 * factor, child: child));
    }
    expect(sizes, const [Size(20, 20), Size(10, 10)]);
  });

  testWidgets('scroll view retains finite parent width and finite scaling',
      (tester) async {
    late Size size;
    await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
            child: SizedBox(
                width: 250,
                child: SingleChildScrollView(
                    child: FlexiConfig(
                        useParentConstraints: true,
                        child:
                            ResponsiveLayout(child: Builder(builder: (context) {
                          size =
                              Size(context.flexi.screenWidth, 20.fh(context));
                          return const SizedBox(height: 50);
                        }))))))));
    expect(size, const Size(250, 20));
  });

  testWidgets('grid reserves space between columns', (tester) async {
    await tester.pumpWidget(const Directionality(
        textDirection: TextDirection.ltr,
        child:
            FlexiGrid(minItemWidth: 200, spacing: 10, children: [SizedBox()])));
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(
        (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        3);
  });
}
