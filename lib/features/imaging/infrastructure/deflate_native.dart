import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../domain/pixel_ops.dart';

/// Executa fora da thread da interface.
Future<R> runHeavy<R>(R Function() work) => Isolate.run(work);

/// PNG RGB completo em um único isolate.
Future<Uint8List> encodePngRgb(Uint8List Function() rgb, int w, int h, int level) =>
    Isolate.run(() {
      final raw = Uint8List(h * (w * 3 + 1));
      filterPngRows(rgb(), w, 0, h, raw);
      final z = ZLibCodec(level: level).encode(raw);
      return assemblePng(w, h, z is Uint8List ? z : Uint8List.fromList(z));
    });
