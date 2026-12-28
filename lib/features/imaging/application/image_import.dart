import 'dart:math' as math;
import 'dart:typed_data';

import '../../specs/domain/play_store_specs.dart';
import '../domain/image_probe.dart';
import 'image_decoder.dart';

enum ImportError { unsupported, corrupted, tooSmall }

class IncomingFile {
  const IncomingFile(this.name, this.read);
  final String name;
  final Future<Uint8List> Function() read;
}

/// Resultado de um arquivo enviado: dimensões ou o motivo da recusa.
class ImportCheck {
  const ImportCheck.ok(this.width, this.height) : error = null;
  const ImportCheck.failed(ImportError this.error) : width = 0, height = 0;

  final int width, height;
  final ImportError? error;
}

/// Confere o arquivo e tenta decodificá-lo antes de aceitá-lo.
Future<ImportCheck> checkIncoming(Uint8List bytes) async {
  final info = probeImage(bytes);
  if (info == null) return const ImportCheck.failed(ImportError.unsupported);
  if (isTruncated(bytes, info.kind)) {
    return const ImportCheck.failed(ImportError.corrupted);
  }
  try {
    final image = await decodeUiImage(bytes, maxSide: 64);
    image.dispose();
  } on Object {
    return const ImportCheck.failed(ImportError.corrupted);
  }
  if (math.min(info.width, info.height) < minSourceSide) {
    return const ImportCheck.failed(ImportError.tooSmall);
  }
  return ImportCheck.ok(info.width, info.height);
}
