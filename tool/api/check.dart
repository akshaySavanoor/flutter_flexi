// Run from the repository root. Uses a separate SDK tooling package so the
// analyzer dependency never constrains applications that install flexi_ui.
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

// Tokenize declarations to ignore comments, formatting and implementation bodies.
String signature(AstNode node, [int? end]) {
  final parts = <String>[];
  for (
    var token = node is AnnotatedNode
        ? node.firstTokenAfterCommentAndMetadata
        : node.beginToken;
    token.offset < (end ?? node.end);
    token = token.next!
  ) {
    if (token.lexeme != ',' || ![')', '}', ']'].contains(token.next?.lexeme)) {
      parts.add(token.lexeme);
    }
    if (token == node.endToken) break;
  }
  return parts.join(' ');
}

Set<String> surface(File entry) {
  final api = <String>{};
  final visited = <Uri>{};
  void visit(File file) {
    if (!visited.add(file.absolute.uri)) return;
    final unit = parseString(
      content: file.readAsStringSync(),
      path: file.path,
    ).unit;
    for (final export in unit.directives.whereType<ExportDirective>()) {
      final uri = export.uri.stringValue!;
      api.add(signature(export));
      if (!uri.startsWith('package:'))
        visit(File.fromUri(file.absolute.uri.resolve(uri)));
    }
    for (final declaration in unit.declarations) {
      final String owner;
      final AstNode body;
      final Iterable<ClassMember> members;
      switch (declaration) {
        case ClassDeclaration d:
          owner = d.namePart.typeName.lexeme;
          body = d.body;
          members = (d.body as BlockClassBody).members;
        case EnumDeclaration d:
          owner = d.namePart.typeName.lexeme;
          body = d.body;
          members = d.body.members;
          if (!owner.startsWith('_')) {
            api.add(
              '$owner values: ${d.body.constants.map((e) => signature(e)).join(', ')}',
            );
          }
        case ExtensionDeclaration d:
          owner = d.name?.lexeme ?? '_';
          body = d.body;
          members = d.body.members;
        case GenericTypeAlias d:
          if (!d.name.lexeme.startsWith('_')) api.add(signature(d));
          continue;
        case FunctionDeclaration d:
          if (!d.name.lexeme.startsWith('_'))
            api.add(signature(d, d.functionExpression.body.offset));
          continue;
        default:
          throw UnsupportedError(
            'Review declaration in ${file.path}: ${declaration.runtimeType}',
          );
      }
      if (owner.startsWith('_')) continue;
      api.add(signature(declaration, body.offset));
      for (final member in members) {
        switch (member) {
          case ConstructorDeclaration c:
            if (!(c.name?.lexeme ?? '').startsWith('_'))
              api.add('$owner: ${signature(c, c.parameters.end)}');
          case MethodDeclaration m:
            if (!m.name.lexeme.startsWith('_'))
              api.add('$owner: ${signature(m, m.body.offset)}');
          case FieldDeclaration f:
            if (f.fields.variables.any((v) => !v.name.lexeme.startsWith('_')))
              api.add('$owner: ${signature(f)}');
          default:
            throw UnsupportedError('Review ${member.runtimeType} in $owner');
        }
      }
    }
  }

  visit(entry);
  return api;
}

void main(List<String> args) {
  final current = surface(File('lib/flexi_ui.dart'));
  if (args.length == 1 && args.single == '--snapshot') {
    stdout.writeln((current.toList()..sort()).join('\n'));
    return;
  }
  final baseline = File(
    args.isEmpty ? 'tool/api/baseline.txt' : args.single,
  ).readAsLinesSync().toSet();
  if (baseline.isEmpty) throw StateError('Empty API baseline');
  final missing = baseline.difference(current);
  for (final line in missing) {
    stderr.writeln('Removed or changed: $line');
  }
  stdout.writeln(
    '${baseline.length} entries checked, ${missing.length} changes requiring review, ${current.difference(baseline).length} additions.',
  );
  if (missing.isNotEmpty) exitCode = 1;
}
