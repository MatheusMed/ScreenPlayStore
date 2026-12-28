/// Decodifica a saída CTC do reconhecedor. O índice 0 é o vazio, seguido dos
/// caracteres do dicionário e, por último, do espaço.
class CtcDecoder {
  CtcDecoder(String dictionary)
    : _chars = dictionary.split('\n').map((l) => l.replaceAll('\r', '')).toList();

  final List<String> _chars;

  /// Quantidade de classes que o modelo precisa ter.
  int get classes => _chars.length + 2;

  (String, double) decode(List<double> probs, int steps, int classCount) {
    if (classCount != classes) {
      throw StateError(
        'O modelo tem $classCount classes e o dicionário, $classes.',
      );
    }
    final out = StringBuffer();
    var last = 0, n = 0;
    var sum = 0.0;
    for (var t = 0; t < steps; t++) {
      var best = 0;
      final row = t * classCount;
      for (var c = 1; c < classCount; c++) {
        if (probs[row + c] > probs[row + best]) best = c;
      }
      if (best != 0 && best != last) {
        out.write(best == classCount - 1 ? ' ' : _chars[best - 1]);
        sum += probs[row + best];
        n++;
      }
      last = best;
    }
    return (out.toString().trim(), n == 0 ? 0 : sum / n);
  }
}
