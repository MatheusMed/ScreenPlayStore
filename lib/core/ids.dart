import 'dart:math';

final _random = Random.secure();

/// Identificador aleatório de 96 bits.
String newId() => [
  for (var i = 0; i < 12; i++)
    _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
