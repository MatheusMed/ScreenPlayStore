import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/composer/domain/auto_composer.dart';
import 'package:screen_play_store/features/composer/domain/phrase_engine.dart';
import 'package:screen_play_store/features/document/domain/screenshot_geometry.dart';
import 'package:screen_play_store/features/document/domain/shot_document.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/render/text_layout.dart';
import 'package:screen_play_store/features/specs/domain/play_store_specs.dart';
import 'package:screen_play_store/features/specs/domain/store_validator.dart';
import 'package:screen_play_store/features/specs/domain/text_policy.dart';

import '../helpers/fixtures.dart';
import '../helpers/screens.dart';

const measurer = FlutterTextMeasurer();
const composer = AutoComposer(measurer);

ComposeSource source({
  int w = 1080,
  int h = 2340,
  NRect focus = cardRect,
  String phrase = 'Entenda seus números num olhar',
  int accent = 0xff2060e0,
  bool sensitive = false,
  bool busy = false,
}) => ComposeSource(
  id: 'x',
  assetId: 'a',
  width: w,
  height: h,
  phrases: [phrase, 'Outra frase bem curta', 'Mais uma frase aqui'],
  analysis: ScreenAnalysis(
    width: w,
    height: h,
    dark: false,
    palette: const [PaletteColor(0xffffffff, 1)],
    accent: accent,
    focus: focus,
    focusReason: FocusReason.card,
    statusBar: 0.03,
    statusBarBusy: busy,
    sensitive: [
      if (sensitive)
        const SensitiveSpot(kind: SensitiveKind.email, rect: NRect(0.1, 0.5, 0.5, 0.03)),
    ],
  ),
);

ShotDocument make(ComposeSource s, TemplateKind t, StoreFormat f, int seed) => composer.compose(
  source: s,
  style: composer.styleFor(reference: s.analysis, seed: seed),
  template: t,
  format: f,
  index: seed % 5,
  count: 5,
  seed: seed,
);

void main() {
  setUpAll(loadAppFonts);

  for (final f in StoreFormat.values) {
    test('garantias em todos os modelos: ${f.name}', () {
      final used = <String>{};
      for (final t in TemplateKind.values) {
        for (final (w, h) in [(1080, 2340), (1080, 1920), (1600, 2560), (1920, 1080), (2560, 1600), (720, 1600)]) {
          for (final focus in const [
            cardRect,
            NRect(0.02, 0.05, 0.96, 0.4),
            NRect(0.05, 0.75, 0.9, 0.2),
          ]) {
            for (var seed = 0; seed < 4; seed++) {
              final d = make(
                source(w: w, h: h, focus: focus, accent: const [0xff2060e0, 0xffffee00, 0xff808080, 0xffe02020][seed]),
                t, f, seed,
              );
              final why = '${t.name} ${w}x$h $focus s$seed -> ${d.template}';
              expect(compositionProblems(d, measurer), isEmpty, reason: why);
              expect(d.layers.whereType<HighlightLayer>(), hasLength(1), reason: why);
              expect(d.texts.length, f.device.allowsTagline ? 1 : 0, reason: why);
              expect(textAreaFraction(d, measurer), lessThanOrEqualTo(0.2), reason: why);
              final codes = validateDocument(d, measurer).map((i) => i.code).toSet()
                ..remove(IssueCode.phoneShotOnLargeScreen);
              expect(codes, isEmpty, reason: why);
              if (d.template == t.name) used.add(d.template);
            }
          }
        }
      }
      expect(used, TemplateKind.values.map((t) => t.name).toSet(),
          reason: 'cada modelo precisa ser usado de verdade, sem cair sempre no reserva');
    });
  }

  test('modelos têm a característica prometida', () {
    ShotDocument d(TemplateKind t) => make(source(), t, StoreFormat.phonePortrait, 1);
    double textY(ShotDocument d) => d.texts.first.rect.y;
    expect(textY(d(TemplateKind.phraseTop)), lessThan(0.25));
    expect(textY(d(TemplateKind.phraseBottom)), greaterThan(0.75));
    expect(d(TemplateKind.tilted).screenshots.first.rotation.abs(), 7);
    final edge = d(TemplateKind.edgeCrop);
    expect(ScreenshotGeometry(edge.screenshots.first, 1080, 1920).outer.bottom, greaterThan(1920));
    expect(d(TemplateKind.twoDevices).screenshots, hasLength(2));
    HighlightEffect fx(TemplateKind t) => d(t).layers.whereType<HighlightLayer>().first.effect;
    expect(fx(TemplateKind.detailZoom), HighlightEffect.zoom);
    expect(fx(TemplateKind.darkGlow), HighlightEffect.glow);
    expect(d(TemplateKind.panorama).background, isA<PatternBackground>().having((b) => b.slices, 'faixas', 5));
    expect(d(TemplateKind.frameless).screenshots.first.frame, FrameKind.none);
    expect(d(TemplateKind.minimal).background, isA<SolidBackground>());
  });

  test('determinismo e variação', () {
    for (final t in TemplateKind.values) {
      expect(make(source(), t, StoreFormat.phonePortrait, 3), make(source(), t, StoreFormat.phonePortrait, 3));
    }
    final plan = [for (var i = 0; i < 8; i++) composer.templateFor(i, 8, 5, 0)];
    expect(plan.toSet().length, 8, reason: 'layouts variados no conjunto');
    expect(plan, [for (var i = 0; i < 8; i++) composer.templateFor(i, 8, 5, 0)]);
    expect(composer.templateFor(0, 8, 5, 1), isNot(plan[0]));
    for (var i = 0; i < 30; i++) {
      expect(composer.templateFor(i, 1, i, 0), isNot(anyOf(TemplateKind.twoDevices, TemplateKind.panorama)));
    }
    final styles = {for (var s = 0; s < 20; s++) composer.styleFor(reference: source().analysis, seed: s).fontFamily};
    expect(styles.length, greaterThan(1));
  });

  test('cor da marca, barra limpa e desfoque de dados pessoais', () {
    final s = source(sensitive: true, busy: true);
    final style = composer.styleFor(reference: s.analysis, seed: 1, brandColor: 0xffd01020);
    expect(style.brand, 0xffd01020);
    final d = make(s, TemplateKind.phraseTop, StoreFormat.phonePortrait, 0);
    expect(d.layers.whereType<BlurLayer>(), hasLength(1));
    expect(d.screenshots.first.statusBar, isNotNull);
  });

  test('frase impossível de caber não é cortada', () {
    final d = make(source(phrase: 'Pneumoultramicroscopicossilicovulcanoconiose ' * 6), TemplateKind.phraseTop,
        StoreFormat.phonePortrait, 0);
    expect(compositionProblems(d, measurer), isEmpty);
  });

  test('modelo neutro do modo manual', () {
    for (final f in StoreFormat.values) {
      final d = neutralDocument(source: source(), format: f, title: 'Meu App', measurer: measurer);
      expect(d.layers.whereType<HighlightLayer>(), isEmpty);
      expect(d.texts.map((t) => t.text), f.device.allowsTagline ? ['Meu App'] : isEmpty);
      if (f.device.allowsTagline) expect(d.texts.first.suggestions, hasLength(3));
      expect(compositionProblems(d, measurer), isEmpty);
    }
  });

  group('frases', () {
    const engine = PhraseEngine();
    test('tamanho, termos e não repetição em conjuntos de 8', () {
      for (final lang in PhraseLanguage.values) {
        for (final type in ScreenType.values) {
          for (final cat in [null, ...AppCategory.values]) {
            final used = <String>{};
            for (var i = 0; i < 8; i++) {
              final p = engine.suggest(PhraseRequest(
                app: AppInfo(name: 'Meu App', category: cat, language: lang), type: type, seed: i, used: used));
              expect(p, hasLength(3), reason: '$lang $type $cat #$i');
              for (final s in p) {
                expect(PhraseEngine.wordCount(s), inInclusiveRange(3, 7), reason: s);
                expect(findDiscouragedTerms(s), isEmpty, reason: s);
                expect(used.contains(s), isFalse, reason: 'repetida: $s');
              }
              used.addAll(p);
            }
          }
        }
      }
    });
    test('acentos, título lido e nome do app proibido', () {
      final p = engine.suggest(const PhraseRequest(app: AppInfo(name: 'X'), type: ScreenType.detail, count: 40));
      expect(p.join(), matches(RegExp('[ãçáéíóúê]')));
      final t = engine.suggest(PhraseRequest(app: const AppInfo(name: 'X'), type: ScreenType.other, count: 5,
          texts: [ocr('Receitas')]));
      expect(t.any((s) => s.contains('Receitas')), isTrue);
      final top = engine.suggest(const PhraseRequest(app: AppInfo(name: 'Top Notas'), type: ScreenType.home, count: 60));
      expect(top.any((s) => s.contains('Top')), isFalse);
      expect(engine.suggest(const PhraseRequest(app: AppInfo(name: 'X'), type: ScreenType.map, seed: 4)),
          engine.suggest(const PhraseRequest(app: AppInfo(name: 'X'), type: ScreenType.map, seed: 4)));
    });
  });
}
