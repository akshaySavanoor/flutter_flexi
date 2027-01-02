import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('hosted view follows size and density changes', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    t.view.devicePixelRatio = 2;
    t.view.physicalSize = const Size(800, 1200);
    await t.pumpWidget(
      ViewCollection(
        views: [
          FlexiWindow(
            view: t.view,
            child: Builder(
              builder: (c) {
                return Text(
                  '${Flexi.widthOf(c)}',
                  textDirection: TextDirection.ltr,
                );
              },
            ),
          ),
        ],
      ),
      wrapWithView: false,
    );
    expect(find.text('400.0'), findsOneWidget);
    t.view.physicalSize = const Size(1600, 1200);
    await t.pump();
    expect(find.text('800.0'), findsOneWidget);
    t.view.devicePixelRatio = 1;
    await t.pump();
    expect(find.text('1600.0'), findsOneWidget);
  });
}
