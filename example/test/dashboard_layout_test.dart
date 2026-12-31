import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flexi_ui_example/main.dart';

void main() {
  for (final size in [
    const Size(320, 640),
    const Size(600, 320),
    const Size(768, 320),
    const Size(820, 1100),
    const Size(1150, 370),
    const Size(1440, 900),
  ]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('dashboard fits $size at scale $scale', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.pumpWidget(const FlexiExampleApp());
        await t.pumpAndSettle();
        expect(find.text("Key Metrics"), findsOneWidget);
        await t.drag(
          find.byType(CustomScrollView).first,
          const Offset(0, -500),
        );
        await t.pumpAndSettle();
      });
    }
  }
}
