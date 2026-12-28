import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/analysis/application/screen_analyzer.dart';
import 'package:screen_play_store/features/analysis/domain/content_analysis.dart';
import 'package:screen_play_store/features/analysis/domain/ctc_decoder.dart';
import 'package:screen_play_store/features/analysis/domain/layout_analysis.dart';
import 'package:screen_play_store/features/analysis/domain/ocr_engine.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/imaging/infrastructure/dart_image_core.dart';

import '../helpers/fixtures.dart';
import '../helpers/screens.dart';

class _Ocr implements OcrEngine {
  _Ocr(this.result);
  final List<OcrText>? result;

  @override
  Future<List<OcrText>> read(RgbaImage image) async =>
      result ?? (throw const OcrUnavailable('teste'));

  @override
  Future<void> dispose() async {}
}

void main() {
  test('tema claro e escuro, paleta e cor de destaque', () {
    final light = analyzeSync(phoneScreen(card: 0xff2060e0));
    expect(light.dark, isFalse);
    expect(light.palette.first.color, 0xffffffff);
    expect(light.accent & 0xff, greaterThan(180));
    final dark = analyzeSync(phoneScreen(bg: 0xff101014, ink: 0xffffffff, card: 0xff303040));
    expect(dark.dark, isTrue);
  });

  test('região principal é o cartão', () {
    final a = analyzeSync(phoneScreen());
    expect(a.focusReason, FocusReason.card);
    final overlap = a.focus.intersect(cardRect)!;
    expect(overlap.area / cardRect.area, greaterThan(0.98));
    expect(a.focus.area, lessThan(cardRect.area * 1.25));
    expect(a.isPortrait, isTrue);
    expect(a.aspect, closeTo(222 / 480, 1e-9));
  });

  test('barra de status, notificações e barra de navegação', () {
    final clean = analyzeSync(phoneScreen());
    expect(clean.statusBar, inInclusiveRange(0.025, 0.06));
    expect(clean.statusBarBusy, isFalse);
    expect(clean.navigationBar, inInclusiveRange(0.012, 0.045));
    expect(analyzeSync(phoneScreen(notifications: true)).statusBarBusy, isTrue);
    final carrier = analyzeSync(phoneScreen(), texts: [ocr('Vivo', const NRect(0.07, 0.012, 0.1, 0.014))]);
    expect(carrier.statusBarBusy, isTrue);
    final clock = analyzeSync(phoneScreen(), texts: [ocr('10:42', const NRect(0.07, 0.012, 0.1, 0.014))]);
    expect(clock.statusBarBusy, isFalse);
    expect(analyzeSync(solidImage(200, 400, 0xffffffff)).statusBar, 0);
    expect(detectSystemBars(solidImage(400, 200, 0xffffffff)).status, 0);
  });

  test('tela vazia, só com texto, foto e lista', () {
    final empty = analyzeSync(solidImage(200, 400, 0xffffffff));
    expect(empty.focusReason, FocusReason.center);
    final text = analyzeSync(solidImage(200, 400, 0xffffffff), texts: [
      ocr('pequeno', const NRect(0.1, 0.6, 0.3, 0.02)),
      ocr('Título', const NRect(0.1, 0.2, 0.6, 0.06)),
    ]);
    expect(text.focusReason, FocusReason.headline);
    expect(text.focus.containsPoint(0.4, 0.23), isTrue);

    final photo = solidImage(200, 400, 0xffffffff);
    for (var y = 120; y < 220; y++) {
      for (var x = 20; x < 180; x++) {
        final i = (y * 200 + x) * 4;
        photo.data[i] = x * 7 % 230;
        photo.data[i + 1] = y * 5 % 230;
        photo.data[i + 2] = (x + y) * 3 % 230;
      }
    }
    expect(analyzeSync(photo).focusReason, FocusReason.image);

    final list = analyzeSync(solidImage(200, 400, 0xffffffff, [
      for (var i = 0; i < 5; i++) (NRect(0.05, 0.15 + i * 0.12, 0.9, 0.09), 0xffeeeeee),
    ]));
    expect(list.blocks.where((b) => b.kind == BlockKind.listItem).length, 5);
    expect(list.type, ScreenType.list);
    final button = analyzeSync(solidImage(200, 400, 0xffffffff, [
      (const NRect(0.1, 0.5, 0.8, 0.07), 0xff2060e0),
    ]));
    expect(button.focusReason, FocusReason.button);
  });

  test('pontuação: maior e mais central vence; função pura', () {
    BlockFeatures f(NRect r, [BlockKind k = BlockKind.card]) =>
        BlockFeatures(kind: k, rect: r, contrast: 0.3, variety: 0.1);
    final good = scoreBlock(f(const NRect(0.1, 0.25, 0.8, 0.25)));
    expect(good, greaterThan(scoreBlock(f(const NRect(0.1, 0.9, 0.3, 0.05)))));
    expect(good, greaterThan(scoreBlock(f(const NRect(0, 0, 1, 0.9)))));
    expect(good, scoreBlock(f(const NRect(0.1, 0.25, 0.8, 0.25))));
    expect(good, inInclusiveRange(0, 1));
  });

  test('tipo da tela', () {
    ScreenType t(List<String> s) => classifyScreen(s, const []);
    expect(t(['Entrar', 'E-mail', 'Senha', 'Esqueci minha senha']), ScreenType.login);
    expect(t(['Carrinho', 'Subtotal', 'Frete', 'Finalizar']), ScreenType.cart);
    expect(t(['Configurações', 'Notificações', 'Idioma']), ScreenType.settings);
    expect(t(['Relatório', 'Despesas', 'Receitas']), ScreenType.chart);
    expect(t(['Messages', 'typing']), ScreenType.chat);
    expect(t(['xyz']), ScreenType.other);
  });

  test('dados pessoais', () {
    List<SensitiveKind> k(String s) => findSensitive([ocr(s)]).map((e) => e.kind).toList();
    expect(k('Contato: ana.silva@exemplo.com.br'), [SensitiveKind.email]);
    expect(k('CPF 529.982.247-25'), [SensitiveKind.cpf]);
    expect(k('52998224725'), [SensitiveKind.cpf]);
    expect(k('11111111111'), isEmpty);
    expect(k('(11) 98765-4321'), [SensitiveKind.phone]);
    expect(k('+55 11 98765-4321'), [SensitiveKind.phone]);
    expect(k(r'Total R$ 1.234,56 em 12/05/2026'), isEmpty);
    expect(isValidCpf('529.982.247-24'), isFalse);
    final spot = findSensitive([ocr('Email: a@b.com', const NRect(0, 0.5, 1, 0.03))]).single;
    expect(spot.rect.x, greaterThan(0.4), reason: 'só o trecho sensível');
  });

  test('CTC: repetição, vazio, acento e espaço', () {
    final d = CtcDecoder('a\nã\nç');
    const c = 5;
    List<double> steps(List<int> ids) => [
      for (final i in ids) ...[for (var k = 0; k < c; k++) k == i ? 0.9 : 0.02],
    ];
    final (text, conf) = d.decode(steps([1, 1, 0, 1, 4, 2, 3, 3]), 8, c);
    expect(text, 'aa ãç');
    expect(conf, closeTo(0.9, 1e-9));
    expect(d.decode(steps([0, 0]), 2, c), ('', 0));
    expect(() => d.decode(steps([0]), 1, 4), throwsStateError);
  });

  test('ida e volta em JSON', () {
    final a = analyzeSync(phoneScreen(), texts: [ocr('a@b.com')]);
    final back = ScreenAnalysis.fromJson(jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>);
    expect(back, a);
  });

  group('ScreenAnalyzer', () {
    late Uint8List png;
    setUpAll(() async => png = await pngBytes(phoneScreen()));

    test('usa o OCR e informa as etapas', () async {
      final stages = <AnalysisStage>[];
      final a = await ScreenAnalyzer(core: const DartImageCore(), ocr: _Ocr([ocr('Carrinho'), ocr('Subtotal')]))
          .analyze(png, width: 222, height: 480, onStage: stages.add);
      expect(stages, AnalysisStage.values);
      expect(a.type, ScreenType.cart);
      expect(a.ocrAvailable, isTrue);
    });

    test('OCR indisponível: segue com a análise clássica', () async {
      Object? error;
      final a = await ScreenAnalyzer(core: const DartImageCore(), ocr: _Ocr(null), onOcrError: (e) => error = e)
          .analyze(png, width: 222, height: 480);
      expect(a.ocrAvailable, isFalse);
      expect(a.focusReason, FocusReason.card);
      expect('$error', contains('teste'));
    });

    test('cancelamento no meio', () async {
      expect(
        ScreenAnalyzer(core: const DartImageCore(), ocr: null)
            .analyze(png, width: 222, height: 480, checkCancelled: () => throw StateError('cancelado')),
        throwsStateError,
      );
    });
  });
}
