import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/domain/pixel_ops.dart';
import 'package:screen_play_store/features/imaging/infrastructure/rust_image_core.dart';

import '../helpers/fixtures.dart';
import 'image_core_contract.dart';

void main() {
  // Sem reserva: se o Rust não estiver rodando de fato, estes testes falham.
  imageCoreContract(
    'RustImageCore',
    () async => RustImageCore(operations: {...RustOp.values}, fallback: null),
  );

  test('paleta de imagem complexa fica dentro da tolerância do Dart', () async {
    final im = noise(120, 90);
    final rust = await RustImageCore(
      operations: {...RustOp.values},
      fallback: null,
    ).palette(im, colors: 8);
    final dart = extractPalette(im, 8);
    expect(rust.length, dart.length);
    for (final (i, e) in rust.indexed) {
      expect(e.weight, closeTo(dart[i].weight, 0.01));
    }
  });

  group('reserva em Dart', () {
    final im = solidImage(8, 8, 0xff336699);
    for (final (name, core) in [
      ('módulo ausente', RustImageCore(open: () async => null)),
      ('módulo que não abre', RustImageCore(open: () async => throw 'x')),
      (
        'operação recusada',
        RustImageCore(open: () async => (_, _, _) async => null),
      ),
      (
        'resposta inválida',
        RustImageCore(open: () async => (_, _, _) async => Uint8List(3)),
      ),
    ]) {
      test(name, () async {
        final small = await core.resize(im, 4, 4);
        expect(small.pixel(0, 0), 0xff336699);
        if (name != 'resposta inválida') {
          expect((await core.encodePng(im))[25], 2);
          expect(await core.palette(im), hasLength(1));
          expect(await core.edgeMask(im), hasLength(64));
          expect(await core.components(Uint8List(64), 8, 8), isEmpty);
          expect(await core.textBoxes(Float32List(64), 8, 8), isEmpty);
          expect(await core.encodeJpeg(im), isNotEmpty);
        }
      });
    }

    test('sem reserva a falha aparece', () async {
      final core = RustImageCore(open: () async => null, fallback: null);
      expect(await core.available, isFalse);
      await expectLater(
        core.resize(im, 2, 2),
        throwsA(isA<RustFailure>()),
      );
      expect('${const RustFailure(RustOp.png)}', contains('png'));
      expect(core, isA<ImageCore>());
    });
  });
}
