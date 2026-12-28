import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/render/text_layout.dart';
import 'package:screen_play_store/features/specs/domain/play_store_specs.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';
import 'package:screen_play_store/features/specs/domain/text_policy.dart';

import '../helpers/fixtures.dart';

ImageFileInfo file(
  int w,
  int h, {
  int bytes = 1000,
  bool alpha = false,
  ImageFileKind kind = ImageFileKind.png,
}) => ImageFileInfo(kind: kind, width: w, height: h, bytes: bytes, hasAlpha: alpha);

Set<IssueCode> codes(Iterable<StoreIssue> i) => i.map((e) => e.code).toSet();

void main() {
  setUpAll(loadAppFonts);

  group('arquivo', () {
    for (final f in StoreFormat.values) {
      test('${f.name}: tamanho exato passa; um pixel de diferença não', () {
        expect(validateFile(file(f.width, f.height), f), isEmpty);
        for (final (dw, dh) in [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          expect(
            codes(validateFile(file(f.width + dw, f.height + dh), f)),
            contains(IssueCode.wrongDimensions),
          );
        }
      });

      test('${f.name}: padrão respeita os limites do aparelho', () {
        final d = f.device;
        expect(f.width, inInclusiveRange(d.minSide, d.maxSide));
        expect(f.height, inInclusiveRange(d.minSide, d.maxSide));
        expect(f.isPortrait ? f.height * 9 : f.width * 9,
            f.isPortrait ? f.width * 16 : f.height * 16);
      });
    }

    test('limites de lado: no limite, um abaixo e um acima', () {
      const p = StoreFormat.phonePortrait, t = StoreFormat.tablet7Portrait;
      expect(codes(validateFile(file(320, 600), p)),
          isNot(contains(IssueCode.sideTooSmall)));
      expect(codes(validateFile(file(319, 600), p)),
          contains(IssueCode.sideTooSmall));
      expect(codes(validateFile(file(1080, 1920), t)),
          isNot(contains(IssueCode.sideTooSmall)));
      expect(codes(validateFile(file(1079, 1920), t)),
          contains(IssueCode.sideTooSmall));
      expect(codes(validateFile(file(2160, 3840), p)),
          isNot(contains(IssueCode.sideTooLarge)));
      expect(codes(validateFile(file(2160, 3841), p)),
          contains(IssueCode.sideTooLarge));
    });

    test('proporção máxima de 2,3', () {
      const p = StoreFormat.phonePortrait;
      expect(codes(validateFile(file(1000, 2300), p)),
          isNot(contains(IssueCode.ratioTooLong)));
      expect(codes(validateFile(file(1000, 2301), p)),
          contains(IssueCode.ratioTooLong));
    });

    test('alfa, tipo e 8 MB são erros', () {
      const p = StoreFormat.phonePortrait;
      expect(validateFile(file(1080, 1920, bytes: maxFileBytes), p), isEmpty);
      final bad = validateFile(
        file(1080, 1920,
            bytes: maxFileBytes + 1, alpha: true, kind: ImageFileKind.other),
        p,
      );
      expect(codes(bad), {
        IssueCode.fileTooLarge,
        IssueCode.hasAlpha,
        IssueCode.unsupportedFile,
      });
      expect(bad.every((i) => i.isError), isTrue);
    });
  });

  group('quantidade', () {
    test('celular', () {
      const p = StoreFormat.phonePortrait;
      expect(codes(validateCount(1, p)), {IssueCode.tooFewImages});
      expect(codes(validateCount(2, p)), {IssueCode.belowRecommendedCount});
      expect(codes(validateCount(3, p)), {IssueCode.belowRecommendedCount});
      expect(validateCount(4, p), isEmpty);
      expect(validateCount(8, p), isEmpty);
      expect(validateCount(9, p).single.isError, isTrue);
    });
    test('telas grandes pedem 4', () {
      for (final f in StoreFormat.values.where((f) => f.device.isLargeScreen)) {
        expect(validateCount(3, f).single, 
            const StoreIssue.warning(IssueCode.tooFewImages, '4'));
        expect(validateCount(4, f), isEmpty);
        expect(validateCount(9, f).single.code, IssueCode.tooManyImages);
      }
    });
  });

  group('termos desaconselhados', () {
    test('ignora maiúsculas e acentos', () {
      for (final s in [
        'BAIXE AGORA', 'Instale ja', 'O MELHOR app', 'Nº 1 do Brasil',
        'App #1', 'top', 'Tudo Novo', 'GRATIS', 'grátis', 'Promocao',
        'Milhões de downloads', 'Download now', 'The best app', 'Free',
      ]) {
        expect(findDiscouragedTerms(s), isNotEmpty, reason: s);
      }
    });
    test('só palavras inteiras', () {
      for (final s in [
        'Tópicos do dia', 'Melhore sua rotina', 'Novembro em dia',
        'Freedom to plan', 'Stop e siga', 'Newsletter diária', 'Notas 10',
      ]) {
        expect(findDiscouragedTerms(s), isEmpty, reason: s);
      }
    });
    test('separa chamada para ação de alegação', () {
      expect(findDiscouragedTerms('Try now').single.kind, PolicyKind.callToAction);
      expect(findDiscouragedTerms('Top').single.kind, PolicyKind.claim);
    });
  });

  group('documento', () {
    const m = FlutterTextMeasurer();
    ShotDocument withText(TextLayer t, {StoreFormat f = StoreFormat.phonePortrait}) =>
        sampleDoc(format: f, layers: [shotLayer().copyWith(cy: 0.8, width: 0.5), t]);

    test('documento bom não gera avisos', () {
      expect(
        validateDocument(
          withText(const TextLayer(id: 't', text: 'Controle seus gastos',
              rect: NRect(0.1, 0.05, 0.8, 0.1), fontSize: 0.06)),
          m,
        ),
        isEmpty,
      );
    });
    test('texto acima de 20%', () {
      final d = withText(const TextLayer(id: 't',
          text: 'Uma frase muito grande que ocupa espaço demais',
          rect: NRect(0.02, 0.02, 0.96, 0.4), fontSize: 0.16));
      expect(textAreaFraction(d, m), greaterThan(0.2));
      expect(codes(validateDocument(d, m)), contains(IssueCode.textTooLarge));
    });
    test('contraste, fora da área e termos', () {
      final d = withText(const TextLayer(id: 't', text: 'Baixe agora',
          rect: NRect(0.6, 0.05, 0.8, 0.1), color: 0xff304050));
      expect(codes(validateDocument(d, m)), containsAll([
        IssueCode.lowContrast, IssueCode.textOutside, IssueCode.discouragedTerm,
      ]));
    });
    test('tela grande: frase e print de celular geram aviso', () {
      final d = withText(const TextLayer(id: 't', text: 'Tudo à mão',
          rect: NRect(0.1, 0.05, 0.8, 0.1), fontSize: 0.03),
          f: StoreFormat.tablet10Landscape);
      expect(codes(validateDocument(d, m)), containsAll([
        IssueCode.textOnLargeScreen, IssueCode.phoneShotOnLargeScreen,
      ]));
    });
    test('ampliação acima de 1,5', () {
      final d = sampleDoc(layers: [shotLayer(w: 360, h: 640).copyWith(width: 0.9)]);
      expect(codes(validateDocument(d, m)), contains(IssueCode.upscaled));
      final ok = sampleDoc(layers: [shotLayer(w: 720, h: 1280).copyWith(width: 0.9)]);
      expect(codes(validateDocument(ok, m)), isNot(contains(IssueCode.upscaled)));
    });
    test('sem print é erro', () {
      expect(validateDocument(sampleDoc(layers: []), m).single,
          const StoreIssue.error(IssueCode.noScreenshot));
    });
    test('texto do selo também conta', () {
      final d = sampleDoc(layers: [shotLayer(), const ShapeLayer(id: 'b',
          kind: ShapeKind.badge, rect: NRect(0, 0, 0.6, 0.4), label: 'Grátis')]);
      expect(codes(validateDocument(d, m)),
          {IssueCode.textTooLarge, IssueCode.discouragedTerm});
    });
  });
}
