import 'dart:io';

/// Confere a cobertura de `domain` e `application` em coverage/lcov.info.
/// Uso: dart run tool/coverage.dart 85
void main(List<String> args) {
  final minimum = double.parse(args.firstOrNull ?? '85');
  final files = <String, (int, int)>{};
  var current = '', hit = 0, total = 0;
  for (final line in File('coverage/lcov.info').readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      current = line.substring(3).replaceAll(r'\', '/');
      hit = total = 0;
    } else if (line.startsWith('DA:')) {
      total++;
      if (!line.endsWith(',0')) hit++;
    } else if (line == 'end_of_record') {
      final layer = RegExp('/(domain|application)/').hasMatch(current);
      final generated = RegExp(r'\.(g|freezed)\.dart$').hasMatch(current);
      if (layer && !generated) files[current] = (hit, total);
    }
  }
  var allHit = 0, all = 0;
  final sorted = files.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  for (final MapEntry(key: name, value: (h, t)) in sorted) {
    allHit += h;
    all += t;
    stdout.writeln('${(100 * h / t).toStringAsFixed(1).padLeft(5)}%  $name');
  }
  final percent = 100 * allHit / all;
  stdout.writeln('Total: ${percent.toStringAsFixed(1)}% ($allHit/$all)');
  if (percent < minimum) {
    stderr.writeln('Abaixo do mínimo de $minimum%.');
    exitCode = 1;
  }
}
