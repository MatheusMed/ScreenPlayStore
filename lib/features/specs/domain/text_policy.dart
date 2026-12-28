/// Termos que a Google Play desaconselha em capturas de tela.
library;

enum PolicyKind { callToAction, claim }

class PolicyMatch {
  const PolicyMatch(this.term, this.kind);
  final String term;
  final PolicyKind kind;

  @override
  String toString() => '$kind:$term';
}

const _callsToAction = [
  'baixe agora',
  'baixe já',
  'baixe grátis',
  'instale já',
  'instale agora',
  'experimente agora',
  'experimente já',
  'jogue agora',
  'compre agora',
  'teste agora',
  'download now',
  'install now',
  'play now',
  'try now',
  'try it now',
  'get it now',
  'buy now',
];

const _claims = [
  'melhor',
  'melhores',
  'nº 1',
  'n 1',
  'n1',
  '#1',
  'número 1',
  'número um',
  'top',
  'novo',
  'nova',
  'novos',
  'novas',
  'grátis',
  'gratuito',
  'gratuita',
  'de graça',
  'desconto',
  'descontos',
  'promoção',
  'promoções',
  'oferta',
  'milhões de downloads',
  'milhão de downloads',
  'mil downloads',
  'app do ano',
  'best',
  'number one',
  'number 1',
  'no 1',
  'new',
  'free',
  'discount',
  'discounts',
  'sale',
  'million downloads',
  'millions of downloads',
  'app of the year',
];

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'ñ': 'n', 'º': 'o', '°': 'o', 'ª': 'a',
};

/// Minúsculas e sem acentos, inclusive marcas combinantes.
String foldText(String s) {
  final out = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    if (r >= 0x300 && r <= 0x36f) continue;
    final ch = String.fromCharCode(r);
    out.write(_accents[ch] ?? ch);
  }
  return out.toString();
}

/// Palavras inteiras. O `#` é preservado para reconhecer `#1`.
List<String> tokenize(String s) => RegExp(
  r'#?[a-z0-9]+',
).allMatches(foldText(s)).map((m) => m[0]!).toList();

final _rules = [
  for (final t in _callsToAction) (t, tokenize(t), PolicyKind.callToAction),
  for (final t in _claims) (t, tokenize(t), PolicyKind.claim),
];

/// Procura termos desaconselhados comparando palavras inteiras.
List<PolicyMatch> findDiscouragedTerms(String text) {
  final words = tokenize(text);
  final found = <PolicyMatch>[];
  for (final (term, tokens, kind) in _rules) {
    for (var i = 0; i + tokens.length <= words.length; i++) {
      var ok = true;
      for (var j = 0; j < tokens.length && ok; j++) {
        ok = words[i + j] == tokens[j];
      }
      if (ok) {
        found.add(PolicyMatch(term, kind));
        break;
      }
    }
  }
  return found;
}
