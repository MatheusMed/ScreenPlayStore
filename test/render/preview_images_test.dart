import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/render/preview_images.dart';

import '../helpers/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Uint8List png;
  setUpAll(() async => png = await pngBytes(solidImage(400, 800, 0xff336699)));

  test('pedidos simultâneos decodificam uma vez e cada um tem seu clone', () async {
    var reads = 0;
    final p = PreviewImages((_) async {
      reads++;
      return png;
    });
    final all = await Future.wait([for (var i = 0; i < 3; i++) p.acquire({'a'})]);
    expect(reads, 1);
    all.first.dispose();
    expect(all.last.image('a')!.debugDisposed, isFalse);
    all[1].dispose();
    all[2].dispose();
    (await p.acquire({'a'})).dispose();
    expect(reads, 1);
    p.dispose();
  });

  test('cache pequeno demais ainda entrega imagens válidas', () async {
    final p = PreviewImages((_) async => png, maxBytes: 1);
    final got = await p.acquire({'a', 'b'});
    expect(got.image('a')!.debugDisposed, isFalse);
    expect(got.image('b')!.debugDisposed, isFalse);
    got.dispose();
    p.dispose();
  });

  test('imagem ausente, ilegível ou com leitura falha fica de fora', () async {
    final p = PreviewImages(
      (id) async => switch (id) {
        'ausente' => null,
        'ruim' => Uint8List.fromList([1, 2, 3]),
        _ => throw StateError('disco'),
      },
    );
    final got = await p.acquire({'ausente', 'ruim', 'erro'});
    expect(got.images, isEmpty);
    p.dispose();
  });

  test('miniatura vem do cache e tem a proporção do formato', () async {
    final p = PreviewImages((_) async => png);
    final doc = sampleDoc(layers: [shotLayer(w: 400, h: 800)]);
    expect(p.cachedThumbnail(doc, 90), isNull);
    final image = (await p.thumbnail(doc, 90))!;
    expect((image.width, image.height), (90, 160));
    final again = p.cachedThumbnail(doc, 90)!;
    image.dispose();
    expect(again.debugDisposed, isFalse);
    again.dispose();
    final other = doc.copyWith(
      background: const ShotBackground.solid(color: 0xff000000),
    );
    expect(p.cachedThumbnail(other, 90), isNull);
    p.dispose();
    expect(await p.thumbnail(other, 90), isNull);
  });
}
