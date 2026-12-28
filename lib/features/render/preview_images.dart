import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../core/lru_cache.dart';
import '../document/domain/shot_document.dart';
import '../imaging/application/image_decoder.dart';
import 'shot_assets.dart';
import 'shot_renderer.dart';

int _bytes(ui.Image i) => i.width * i.height * 4;

class _Loading {
  _Loading(this.image);
  final Future<ui.Image?> image;
  int waiting = 0;
}

/// Versões reduzidas dos prints e miniaturas, com limite de memória.
///
/// Quem pede recebe um clone e é responsável por liberá-lo; o cache libera a
/// própria cópia ao descartar.
class PreviewImages {
  PreviewImages(this._read, {int maxBytes = 96 * 1024 * 1024})
    : _images = LruCache(
        maxCost: maxBytes,
        costOf: _bytes,
        onEvict: (i) => i.dispose(),
      ),
      _thumbs = LruCache(
        maxCost: maxBytes ~/ 2,
        costOf: _bytes,
        onEvict: (i) => i.dispose(),
      );

  final Future<Uint8List?> Function(String assetId) _read;
  final LruCache<String, ui.Image> _images;
  final LruCache<(ShotDocument, int), ui.Image> _thumbs;
  final _loading = <String, _Loading>{};
  Future<void> _queue = Future.value();
  bool _disposed = false;

  static const previewSide = 1280;

  Future<ui.Image?> _decode(String id) async {
    try {
      final bytes = await _read(id);
      if (bytes == null) return null;
      final image = await decodeUiImage(bytes, maxSide: previewSide);
      if (_disposed) {
        image.dispose();
        return null;
      }
      _images.put(id, image.clone());
      return image;
    } on Object {
      return null;
    }
  }

  /// Clone da imagem. Pedidos simultâneos dividem a mesma decodificação, e o
  /// último a receber libera a cópia que não ficou no cache.
  Future<ui.Image?> _clone(String id) async {
    final hit = _images.get(id);
    if (hit != null) return hit.clone();
    final job = _loading[id] ??= _Loading(_decode(id));
    job.waiting++;
    final image = await job.image;
    final copy = image?.clone();
    if (--job.waiting == 0) {
      image?.dispose();
      _loading.remove(id);
    }
    return copy;
  }

  /// Clones das imagens pedidas. As que não puderem ser lidas ficam de fora.
  Future<MapShotAssets> acquire(Set<String> ids) async {
    final out = <String, ui.Image>{};
    for (final id in ids) {
      final image = await _clone(id);
      if (image != null) out[id] = image;
    }
    return MapShotAssets(out);
  }

  ui.Image? cachedThumbnail(ShotDocument doc, int width) =>
      _thumbs.get((doc, width))?.clone();

  /// Miniatura desenhada pelo mesmo renderizador da exportação. Uma por vez,
  /// para não acumular trabalho em um único quadro.
  Future<ui.Image?> thumbnail(ShotDocument doc, int width) {
    final hit = cachedThumbnail(doc, width);
    if (hit != null) return Future.value(hit);
    final result = _queue.then((_) async {
      final again = cachedThumbnail(doc, width);
      if (again != null) return again;
      if (_disposed) return null;
      final assets = await acquire(doc.assetIds);
      try {
        final image = renderImageSync(
          doc,
          assets,
          width,
          (width / doc.format.aspect).round(),
        );
        _thumbs.put((doc, width), image);
        return image.clone();
      } finally {
        assets.dispose();
      }
    });
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// PNG reduzido, usado apenas pela IA em nuvem opcional.
  Future<Uint8List> reducedPng(Uint8List bytes, int side) async {
    final image = await decodeUiImage(bytes, maxSide: side);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  void dispose() {
    _disposed = true;
    _images.clear();
    _thumbs.clear();
  }
}
