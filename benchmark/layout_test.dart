// Run with flutter test --enable-vmservice -r expanded benchmark/layout_test.dart
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:isolate';

import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vm_service/vm_service_io.dart';

Map<String, int> distribution(List<int> samples) {
  samples.sort();
  return {
    'samples': samples.length,
    'medianUs': samples[samples.length ~/ 2],
    'p95Us': samples[(samples.length * .95).ceil() - 1]
  };
}

void main() {
  testWidgets('resize, scroll and unmount a 10,000 item grid', (tester) async {
    final widths = <int>[], scrolls = <int>[];
    var built = 0;
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final grid = Directionality(
        textDirection: TextDirection.ltr,
        child: FlexiConfig(
            useParentConstraints: true,
            child: CustomScrollView(controller: controller, slivers: [
              FlexiSliverGrid(
                  minItemWidth: 120,
                  spacing: 8,
                  itemCount: 10000,
                  itemBuilder: (context, index) {
                    built++;
                    return ColoredBox(
                        color: Color(0xff000000 + index),
                        child: Center(child: Text('$index')));
                  })
            ])));
    Widget frame(double width) =>
        Center(child: SizedBox(width: width, height: 500, child: grid));
    await tester.pumpWidget(frame(360));
    final first = built;
    expect(first, inInclusiveRange(1, 100));
    for (var i = 0; i < 70; i++) {
      final watch = Stopwatch()..start();
      await tester.pumpWidget(frame(360 + (i % 20) * 22));
      if (i >= 10) widths.add(watch.elapsedMicroseconds);
    }
    for (var i = 0; i < 70; i++) {
      final watch = Stopwatch()..start();
      controller.jumpTo((i + 1) * 180.0);
      await tester.pump();
      if (i >= 10) scrolls.add(watch.elapsedMicroseconds);
    }
    expect(built, lessThan(10000));
    final service = (await tester.runAsync(() async {
      final uri = (await developer.Service.getInfo()).serverWebSocketUri;
      if (uri == null) throw StateError('Run with --enable-vmservice');
      return vmServiceConnectUri(uri.toString());
    }))!;
    addTearDown(service.dispose);
    Future<Map<String, int>> measure(int cycles) async {
      final sample = await tester.runAsync(() async {
        final profile = await service.getAllocationProfile(
            developer.Service.getIsolateId(Isolate.current)!,
            gc: true);
        final classes = profile.members!;
        int live(String name) => classes
            .where((s) => s.classRef?.name == name)
            .fold(0, (total, s) => total + (s.instancesCurrent ?? 0));
        return {
          'cycles': cycles,
          'heapBytes': profile.memoryUsage!.heapUsage!,
          'rssBytes': ProcessInfo.currentRss,
          'liveGridElements': live('SliverMultiBoxAdaptorElement'),
          'liveConfigs': live('FlexiInheritedWidget')
        };
      });
      return sample!;
    }

    final mounted = await measure(0);
    expect(mounted['liveConfigs'], greaterThan(0));
    expect(mounted['liveGridElements'], greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
    final samples = <Map<String, int>>[];
    for (var batch = 0; batch <= 3; batch++) {
      for (var i = 0; i < 10; i++) {
        await tester.pumpWidget(frame(720));
        await tester.pumpWidget(const SizedBox.shrink());
      }
      expect(controller.hasClients, isFalse);
      samples.add(await measure((batch + 1) * 10));
    }
    debugPrint(
        jsonEncode({
          'initialTiles': first,
          'resize': distribution(widths),
          'scroll': distribution(scrolls),
          'mounted': mounted,
          'postGc': samples
        }),
        wrapWidth: 1024);
    for (final sample in samples) {
      expect(sample['liveConfigs'], 0);
      expect(sample['liveGridElements'], 0);
    }
  });
}
