import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('large grids build a viewport at a time', (tester) async {
    final built = <int>{};
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: CustomScrollView(slivers: [
        FlexiSliverGrid(
          minItemWidth: 180,
          itemCount: 10000,
          itemBuilder: (context, index) {
            built.add(index);
            return SizedBox(key: ValueKey(index));
          },
        ),
      ]),
    ));
    expect(built, contains(0));
    expect(built.length, lessThan(100));
    final initialCount = built.length;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(built.length, greaterThan(initialCount));
    expect(built, isNot(contains(9999)));
  });

  testWidgets('grid adapts to padding, direction and narrow panes',
      (tester) async {
    Widget view(double width, TextDirection direction, {int count = 6}) =>
        Directionality(
            textDirection: direction,
            child: Center(
                child: SizedBox(
              width: width,
              child: CustomScrollView(slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  sliver: FlexiSliverGrid(
                    minItemWidth: 200,
                    spacing: 10,
                    childAspectRatio: 2,
                    itemCount: count,
                    itemBuilder: (_, index) => SizedBox(key: ValueKey(index)),
                  ),
                ),
              ]),
            )));
    final first = find.byKey(const ValueKey(0));
    final second = find.byKey(const ValueKey(1));
    await tester.pumpWidget(view(430, TextDirection.rtl));
    expect(tester.getSize(first), const Size(200, 100));
    expect(tester.getTopLeft(first).dx - tester.getTopLeft(second).dx, 210);
    await tester.pumpWidget(view(429, TextDirection.ltr));
    expect(tester.getSize(first).width, 409);
    expect(
        tester.getTopLeft(second).dy, greaterThan(tester.getTopLeft(first).dy));
    await tester.pumpWidget(view(150, TextDirection.ltr));
    expect(tester.getSize(first).width, 130);
    await tester.pumpWidget(view(150, TextDirection.ltr, count: 0));
    expect(first, findsNothing);
  });
}
