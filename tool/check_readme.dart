import 'dart:io';

// Compile the Dart examples together, then mount the quick start and pane example.
Future<void> main() async {
  final readme = File('README.md').readAsStringSync();
  final blocks = RegExp(r'```dart\r?\n([\s\S]*?)\r?\n```').allMatches(readme);
  final imports = <String>{};
  final declarations = StringBuffer();
  final expressions = StringBuffer();
  for (final match in blocks) {
    final lines = match[1]!.split('\n');
    while (lines.isNotEmpty && lines.first.startsWith('import ')) {
      imports.add(lines.removeAt(0));
    }
    final snippet = lines.join('\n').trim();
    (snippet.startsWith('final ') ? expressions : declarations)
        .writeln(snippet);
  }
  if (blocks.isEmpty) throw StateError('No Dart examples found.');
  final temp = Directory.current.createTempSync('readme_check_');
  try {
    File('${temp.path}/snippets.dart').writeAsStringSync('''
${imports.join('\n')}
$declarations
void checkExpressions(BuildContext context) {
$expressions
}
''');
    final test = File('${temp.path}/readme_test.dart');
    test.writeAsStringSync("""
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flexi_ui/flexi_ui.dart';
import 'snippets.dart' as docs;
void main() {
  testWidgets('README quick start', (t) async {
    await t.pumpWidget(const FlexiConfig(child: docs.InboxApp()));
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Select a message'), findsOneWidget);
    await t.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: docs.adaptivePage(Builder(builder: (context) {
        docs.checkExpressions(context);
        return docs.inbox(const Text('List'), const Text('Details'));
      })),
    ));
    expect(find.text('Details'), findsOneWidget);
  });
}
""");
    final process = await Process.start(
        'flutter', ['test', '--no-pub', '-r', 'expanded', test.path],
        mode: ProcessStartMode.inheritStdio, runInShell: Platform.isWindows);
    exitCode = await process.exitCode;
    if (exitCode == 0) {
      stdout.writeln('Compiled ${blocks.length} README examples.');
    }
  } finally {
    temp.deleteSync(recursive: true);
  }
}
