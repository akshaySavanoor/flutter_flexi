import 'dart:ui' as ui;

import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const labels = {
    'ar': 'عرض تفاصيل الحساب والطلبات السابقة',
    'de': 'Kontodetails und frühere Bestellungen anzeigen',
    'ja': 'アカウントの詳細と過去の注文を表示',
  };
  for (final entry in labels.entries) {
    testWidgets('foldable at 200% text with locale ${entry.key}', (t) async {
      final locale = Locale(entry.key);
      final rtl = entry.key == 'ar';
      var taps = 0;
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xff000000),
          locale: locale,
          supportedLocales: [locale],
          localizationsDelegates: const [GlobalWidgetsLocalizations.delegate],
          builder: (c, _) => MediaQuery(
            data: MediaQuery.of(c).copyWith(
              textScaler: const TextScaler.linear(2),
              disableAnimations: true,
              displayFeatures: const [
                ui.DisplayFeature(
                  bounds: Rect.fromLTWH(320, 0, 20, 600),
                  type: ui.DisplayFeatureType.hinge,
                  state: ui.DisplayFeatureState.unknown,
                ),
              ],
            ),
            child: FlexiConfig(
              child: FlexiDisplay(
                builder: (pane, index, count, bounds) {
                  expect(count, 2);
                  expect(Localizations.localeOf(pane), locale);
                  expect(
                    Directionality.of(pane),
                    rtl ? TextDirection.rtl : TextDirection.ltr,
                  );
                  expect(FlexiMotion.durationShort(pane), Duration.zero);
                  if (index != 0) return const SizedBox.expand();
                  return Center(
                    child: Semantics(
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => taps++,
                        child: FlexiMinTapTarget(
                          child: Text(
                            entry.value,
                            style: FlexiTextStyles.body(pane),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel(entry.value), findsOneWidget);
      expect(
        t.getCenter(find.text(entry.value)).dx,
        rtl ? greaterThan(340) : lessThan(320),
      );
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await t.tap(find.text(entry.value));
      expect(taps, 1);
    });
  }
}
