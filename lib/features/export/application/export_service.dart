import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../document/domain/shot_document.dart';
import '../../imaging/application/image_decoder.dart';
import '../../imaging/domain/image_core.dart';
import '../../imaging/domain/image_probe.dart';
import '../../render/shot_assets.dart';
import '../../render/shot_renderer.dart';
import '../../specs/domain/play_store_specs.dart';
import '../../specs/domain/store_validator.dart';

class ExportedFile {
  const ExportedFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/// O arquivo gerado não passou na conferência final.
class ExportRejected implements Exception {
  const ExportRejected(this.issues);
  final List<StoreIssue> issues;

  /// O único problema é o tamanho, então JPEG resolve.
  bool get jpegWouldHelp =>
      issues.isNotEmpty && issues.every((i) => i.code == IssueCode.fileTooLarge);

  @override
  String toString() => 'ExportRejected($issues)';
}

class MissingImage implements Exception {
  const MissingImage(this.assetId);
  final String assetId;

  @override
  String toString() => 'Imagem original não encontrada: $assetId';
}

/// Redesenha o documento em tamanho real, codifica, reabre e valida.
class ExportService {
  const ExportService({required this.core, required this.readAsset});

  /// Qualidades tentadas, até caber no limite da loja.
  static const jpegQualities = [95, 90, 85, 80];

  final ImageCore core;
  final Future<Uint8List?> Function(String assetId) readAsset;

  Future<Uint8List> encode(ShotDocument doc, {bool jpeg = false}) async {
    final assets = MapShotAssets({});
    final RgbaImage pixels;
    try {
      for (final id in doc.assetIds) {
        final bytes = await readAsset(id);
        if (bytes == null) throw MissingImage(id);
        assets.images[id] = await decodeUiImage(bytes);
      }
      pixels = await renderPixels(doc, assets);
    } finally {
      assets.dispose();
    }

    if (jpeg) {
      var out = await core.encodeJpeg(pixels, quality: jpegQualities.first);
      for (final q in jpegQualities.skip(1)) {
        if (out.length <= maxFileBytes) break;
        out = await core.encodeJpeg(pixels, quality: q);
      }
      await _check(out, doc);
      return out;
    }
    var out = await core.encodePng(pixels);
    if (validateFile(probeImage(out)!, doc.format).any(
      (i) => i.code == IssueCode.fileTooLarge,
    )) {
      out = await core.encodePng(pixels, level: 9);
    }
    await _check(out, doc);
    return out;
  }

  /// Confere o arquivo final como se tivesse acabado de ser aberto.
  Future<void> _check(Uint8List bytes, ShotDocument doc) async {
    final info = probeImage(bytes);
    if (info == null) {
      throw const ExportRejected([
        StoreIssue.error(IssueCode.unsupportedFile),
      ]);
    }
    final issues = validateFile(info, doc.format);
    if (issues.isNotEmpty) throw ExportRejected(issues);
    final image = await decodeUiImage(bytes);
    final ok = image.width == info.width && image.height == info.height;
    image.dispose();
    if (!ok) {
      throw const ExportRejected([
        StoreIssue.error(IssueCode.wrongDimensions),
      ]);
    }
  }
}

/// Os PNGs já estão comprimidos, então o ZIP só os agrupa.
Uint8List buildZip(List<ExportedFile> files) {
  final archive = Archive();
  for (final f in files) {
    archive.addFile(
      ArchiveFile.bytes(f.name, f.bytes)..compression = CompressionType.none,
    );
  }
  return ZipEncoder().encodeBytes(archive);
}
