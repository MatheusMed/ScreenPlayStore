// Gera os arquivos ARB a partir de tool/l10n.tsv (chave, português, inglês).
// Uso: dart run tool/gen_arb.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final pt = <String, Object>{'@@locale': 'pt'};
  final en = <String, Object>{'@@locale': 'en'};
  for (final line in File('tool/l10n.tsv').readAsLinesSync()) {
    if (line.trim().isEmpty) continue;
    final [head, p, e] = line.split('\t');
    final m = RegExp(r'^(\w+)(?:\((.*)\))?$').firstMatch(head)!;
    final key = m[1]!;
    pt[key] = p;
    en[key] = e;
    if (m[2] case final args?) {
      pt['@$key'] = {
        'placeholders': {
          for (final a in args.split(','))
            a.split(':').first: {
              'type': a.contains(':') ? a.split(':').last : 'String',
            },
        },
      };
    }
  }
  const j = JsonEncoder.withIndent('  ');
  File('lib/l10n/app_pt.arb').writeAsStringSync('${j.convert(pt)}\n');
  File('lib/l10n/app_en.arb').writeAsStringSync('${j.convert(en)}\n');
}
