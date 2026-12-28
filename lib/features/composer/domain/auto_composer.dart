import 'dart:math' as math;

import '../../../core/color_math.dart';
import '../../../core/geometry.dart';
import '../../analysis/domain/screen_analysis.dart';
import '../../document/domain/screenshot_geometry.dart';
import '../../document/domain/shot_document.dart';
import '../../document/domain/text_measurer.dart';
import '../../specs/domain/play_store_specs.dart';
import '../../specs/domain/store_validator.dart';

/// Modelos do modo automático.
enum TemplateKind {
  phraseTop,
  phraseBottom,
  tilted,
  edgeCrop,
  twoDevices,
  detailZoom,
  panorama,
  minimal,
  darkGlow,
  frameless,
}

/// Um print pronto para ser composto.
class ComposeSource {
  const ComposeSource({
    required this.id,
    required this.assetId,
    required this.width,
    required this.height,
    required this.analysis,
    this.phrases = const [],
  });

  final String id, assetId;
  final int width, height;
  final ScreenAnalysis analysis;
  final List<String> phrases;
}

/// Identidade comum a todas as imagens do conjunto.
class SetStyle {
  const SetStyle({
    required this.hue,
    required this.chroma,
    required this.light,
    required this.fontFamily,
    required this.weight,
    required this.frameColor,
    required this.pattern,
    required this.angle,
    required this.brand,
  });

  final double hue, chroma;

  /// Fundo claro com texto escuro, ou o contrário.
  final bool light;
  final String fontFamily;
  final int weight;
  final Argb frameColor;

  /// Motivo decorativo; nulo usa gradiente.
  final PatternKind? pattern;
  final double angle;
  final Argb brand;

  Argb tone(double l, [double k = 1]) => OkLab.lch(l, chroma * k, hue).toArgb();
}

class _Slots {
  const _Slots(this.text, this.device);
  final NRect text, device;
}

/// Monta documentos editáveis. Mesma entrada e mesma semente dão sempre o
/// mesmo resultado.
class AutoComposer {
  const AutoComposer(this.measurer);

  final TextMeasurer measurer;

  /// Margem de segurança em relação aos 20% da loja.
  static const _maxTextArea = maxTextAreaFraction * 0.92;

  SetStyle styleFor({
    required ScreenAnalysis reference,
    required int seed,
    int? brandColor,
  }) {
    final r = math.Random(seed * 131 + 7);
    final base = opaque(brandColor ?? reference.accent);
    final lab = OkLab.fromArgb(base);
    final neutral = lab.chroma < 0.035;
    const fonts = [('Poppins', 700), ('Kanit', 600), ('Barlow', 800), ('Lato', 900)];
    final (font, weight) = fonts[r.nextInt(fonts.length)];
    const patterns = [null, null, PatternKind.circles, PatternKind.waves, PatternKind.dots];
    return SetStyle(
      hue: neutral ? 4.6 : lab.hue,
      chroma: neutral ? 0.03 : lab.chroma.clamp(0.07, 0.17),
      light: r.nextInt(3) == 0,
      fontFamily: font,
      weight: weight,
      frameColor: r.nextBool() ? 0xff17171b : 0xff2c2c33,
      pattern: patterns[r.nextInt(patterns.length)],
      angle: const [90.0, 60.0, 120.0][r.nextInt(3)],
      brand: base,
    );
  }

  /// Escolhe um modelo para cada posição, sem repetir vizinhos.
  TemplateKind templateFor(int index, int count, int styleSeed, int itemSeed) {
    final order = TemplateKind.values
        .where((t) => count > 1 || (t != TemplateKind.twoDevices && t != TemplateKind.panorama))
        .toList()
      ..shuffle(math.Random(styleSeed * 31 + 3));
    return order[(index + itemSeed) % order.length];
  }

  ShotDocument compose({
    required ComposeSource source,
    required SetStyle style,
    required TemplateKind template,
    required StoreFormat format,
    required int index,
    required int count,
    int seed = 0,
    ComposeSource? companion,
  }) {
    // Se um modelo não cobrir todas as garantias com este print, cai para um
    // mais simples. O último sempre cabe, pois mostra o aparelho inteiro.
    for (final t in {template, TemplateKind.minimal, TemplateKind.phraseTop}) {
      for (final plain in [false, true]) {
        final doc = _build(source, style, t, format, index, count, seed, companion, plain);
        final silent = format.device.allowsTagline &&
            source.phrases.isNotEmpty &&
            doc.texts.isEmpty;
        if (!silent && compositionProblems(doc, measurer).isEmpty) return doc;
      }
    }
    return _build(source, style, TemplateKind.phraseTop, format, index, count, seed, null, true, noText: true);
  }

  ShotBackground _background(SetStyle s, TemplateKind t, int index, int count) {
    if (t == TemplateKind.darkGlow) {
      return ShotBackground.gradient(
        colors: [s.tone(0.20, 0.5), s.tone(0.12, 0.35)],
        angle: 90,
      );
    }
    if (t == TemplateKind.minimal) {
      return ShotBackground.solid(color: s.light ? s.tone(0.97, 0.12) : s.tone(0.30, 0.7));
    }
    final a = s.light ? s.tone(0.95, 0.3) : s.tone(0.42);
    final b = s.light ? s.tone(0.88, 0.45) : s.tone(0.30, 0.9);
    final slices = math.max(1, count), slice = index.clamp(0, slices - 1);
    final motif = t == TemplateKind.panorama ? PatternKind.waves : s.pattern;
    if (motif != null) {
      return ShotBackground.pattern(
        kind: motif,
        color: a,
        foreground: s.light ? withAlpha(s.tone(0.6), 0.10) : 0x14ffffff,
        scale: motif == PatternKind.dots ? 0.07 : 0.1,
        slice: slice,
        slices: slices,
      );
    }
    return ShotBackground.gradient(colors: [a, b], angle: s.angle);
  }

  _Slots _slots(TemplateKind t, StoreFormat f, double shotAspect, bool withText) {
    if (!withText) {
      return const _Slots(NRect(0, 0, 0, 0), NRect(0.04, 0.045, 0.92, 0.91));
    }
    final bottom = t == TemplateKind.phraseBottom;
    if (!f.isPortrait && shotAspect < 1.1) {
      // Print vertical em imagem horizontal: frase ao lado.
      return bottom
          ? const _Slots(NRect(0.53, 0.14, 0.42, 0.72), NRect(0.05, 0.06, 0.44, 0.88))
          : const _Slots(NRect(0.05, 0.14, 0.42, 0.72), NRect(0.51, 0.06, 0.44, 0.88));
    }
    return bottom
        ? const _Slots(NRect(0.07, 0.785, 0.86, 0.175), NRect(0.06, 0.04, 0.88, 0.72))
        : const _Slots(NRect(0.07, 0.04, 0.86, 0.175), NRect(0.06, 0.24, 0.88, 0.72));
  }

  /// Maior tamanho em que o conjunto girado cabe em [slot].
  ScreenshotLayer _fit(ScreenshotLayer s, NRect slot, double w, double h) {
    final k = ScreenshotGeometry.heightFactor(s);
    final a = s.rotation.abs() * math.pi / 180;
    final bw = math.cos(a) + k * math.sin(a), bh = math.sin(a) + k * math.cos(a);
    var px = math.min(slot.w * w / bw, slot.h * h / bh);
    // Não amplia o print além do limite recomendado.
    final inner = 1 - FrameInsets.of(s.frame).side * 2;
    px = math.min(px, s.sourceWidth * s.crop.w * maxUpscale * 0.99 / inner);
    return s.copyWith(cx: slot.cx, cy: slot.cy, width: px / w);
  }

  TextLayer? _fitText(TextLayer base, NRect slot, double w, double h, bool side) {
    final maxLines = side ? 5 : 3;
    var size = side ? 0.058 : (w > h ? 0.05 : 0.098);
    while (size > 0.018) {
      final t = base.copyWith(rect: slot, fontSize: size);
      final m = measurer.measure(t, w, h);
      if (m.wordsIntact &&
          m.lineRects.length <= maxLines &&
          m.bounds.h <= slot.h * h &&
          m.area <= _maxTextArea * w * h) {
        final top = slot.y * h + (slot.h * h - m.bounds.h) / 2;
        final offset = m.bounds.y - slot.y * h;
        return t.copyWith(
          rect: NRect(slot.x, (top - offset) / h, slot.w, m.bounds.h / h),
        );
      }
      size *= 0.95;
    }
    return null;
  }

  ShotDocument _build(
    ComposeSource src,
    SetStyle style,
    TemplateKind t,
    StoreFormat format,
    int index,
    int count,
    int seed,
    ComposeSource? companion,
    bool plain, {
    bool noText = false,
  }) {
    final w = format.width.toDouble(), h = format.height.toDouble();
    final withText = !noText && format.device.allowsTagline && src.phrases.isNotEmpty;
    final a = src.analysis;
    final aspect = src.width / src.height;
    final side = withText && !format.isPortrait && aspect < 1.1;
    final slots = _slots(t, format, aspect, withText);
    final r = math.Random(seed * 53 + index * 7 + t.index);
    final background = _background(style, t, index, count);
    final behind = backgroundColors(background);
    final darkBg = behind.every((c) => relativeLuminance(c) < 0.2);

    final frame = t == TemplateKind.frameless
        ? FrameKind.none
        : aspect < 0.62
        ? FrameKind.phone
        : aspect < 1.1 || format.device != DeviceType.chromebook
        ? (aspect > 1.65 && format.device == DeviceType.phone ? FrameKind.phone : FrameKind.tablet)
        : FrameKind.laptop;
    // O raio é relativo à largura; telas largas precisam de um valor menor.
    final radius = switch (frame) {
      FrameKind.none => aspect < 1 ? 0.045 : 0.022,
      FrameKind.phone => aspect < 1 ? 0.11 : 0.055,
      FrameKind.tablet => 0.055,
      FrameKind.laptop => 0.025,
    };
    final rotation = plain
        ? 0.0
        : switch (t) {
            TemplateKind.tilted => r.nextBool() ? 7.0 : -7.0,
            TemplateKind.twoDevices => 4.0,
            _ => 0.0,
          };

    var shot = ScreenshotLayer(
      id: 'shot',
      assetId: src.assetId,
      sourceWidth: src.width,
      sourceHeight: src.height,
      frame: frame,
      frameColor: style.frameColor,
      cornerRadius: radius,
      rotation: rotation,
      shadow: t == TemplateKind.minimal
          ? const ShadowSpec(color: 0x33000000, blur: 0.03, dy: 0.008)
          : const ShadowSpec(color: 0x66000000, blur: 0.05, dy: 0.018),
      statusBar: a.statusBarBusy
          ? CleanStatusBar(
              height: a.statusBar,
              background: a.statusBarColor,
              foreground: relativeLuminance(a.statusBarColor) > 0.3
                  ? 0xff111111
                  : 0xffffffff,
            )
          : null,
    );
    shot = _fit(shot, slots.device, w, h);
    if (t == TemplateKind.edgeCrop && !plain) {
      shot = _bleed(shot, a.focus, slots.device, w, h);
    }

    ScreenshotLayer? back;
    if (t == TemplateKind.twoDevices && !plain) {
      final other = companion ?? src;
      final small = NRect.centered(
        slots.device.cx,
        slots.device.cy,
        slots.device.w,
        slots.device.h * 0.9,
      );
      shot = _fit(shot, small, w, h);
      final shift = math.min(0.17, shot.width * 0.32) * (r.nextBool() ? 1 : -1);
      shot = shot.copyWith(cx: slots.device.cx + shift);
      back = _fit(
        shot.copyWith(
          id: 'shot2',
          assetId: other.assetId,
          sourceWidth: other.width,
          sourceHeight: other.height,
          rotation: -5,
          statusBar: null,
        ),
        NRect.centered(small.cx, small.cy, small.w, small.h * 0.88),
        w,
        h,
      ).copyWith(cx: slots.device.cx - shift);
    }

    final accent = ensureContrast(
      OkLab.lch(darkBg ? 0.85 : 0.5, math.max(style.chroma, 0.12), style.hue).toArgb(),
      behind,
      minTextContrast,
    );
    final text = !withText
        ? null
        : _fitText(
            TextLayer(
              id: 'text',
              text: src.phrases.first,
              rect: slots.text,
              fontFamily: style.fontFamily,
              weight: style.weight,
              align: side ? TextAlignment.left : TextAlignment.center,
              color: ensureContrast(
                darkBg ? 0xffffffff : style.tone(0.25, 0.6),
                behind,
                minTextContrast,
              ),
              emphasis: t == TemplateKind.minimal ? null : _emphasis(src.phrases.first),
              emphasisColor: accent,
              suggestions: src.phrases,
            ),
            slots.text,
            w,
            h,
            side,
          );

    final effect = plain
        ? HighlightEffect.outline
        : switch (t) {
            TemplateKind.detailZoom => HighlightEffect.zoom,
            TemplateKind.darkGlow => HighlightEffect.glow,
            TemplateKind.minimal => HighlightEffect.shadow,
            TemplateKind.frameless => HighlightEffect.dim,
            _ => const [
              HighlightEffect.outline,
              HighlightEffect.dim,
              HighlightEffect.shadow,
              HighlightEffect.glow,
            ][r.nextInt(4)],
          };
    final onScreen = a.dark ? 0.82 : 0.55;
    return ShotDocument(
      id: src.id,
      format: format,
      template: t.name,
      background: background,
      layers: [
        ?back,
        shot,
        // Dados pessoais já saem desfocados; o usuário pode remover.
        for (final (i, s) in a.sensitive.indexed)
          BlurLayer(id: 'blur$i', targetId: 'shot', region: s.rect),
        HighlightLayer(
          id: 'highlight',
          targetId: 'shot',
          region: a.focus,
          effect: effect,
          intensity: effect == HighlightEffect.dim ? 0.45 : 0.55,
          color: effect == HighlightEffect.zoom
              ? 0xffffffff
              : OkLab.lch(onScreen, math.max(style.chroma, 0.14), style.hue).toArgb(),
        ),
        ?text,
      ],
    );
  }

  /// Aparelho maior, saindo pela borda oposta à frase, com o foco visível.
  ScreenshotLayer _bleed(
    ScreenshotLayer s,
    NRect focus,
    NRect slot,
    double w,
    double h,
  ) {
    for (var k = 1.38; k > 1.02; k -= 0.06) {
      final inner = 1 - FrameInsets.of(s.frame).side * 2;
      final width = s.width * k;
      if (width > 0.9 || width * w * inner > s.sourceWidth * maxUpscale) continue;
      final big = s.copyWith(width: width);
      final height = ScreenshotGeometry.heightFactor(big) * width * w / h;
      final placed = big.copyWith(cy: slot.y + height / 2);
      final f = ScreenshotGeometry(placed, w, h).regionBounds(focus);
      if (f.bottom <= h * 0.97) return placed;
    }
    return s;
  }

  static String? _emphasis(String phrase) {
    final words = phrase.split(RegExp(r'\s+')).map(
      (w) => w.replaceAll(RegExp(r'[^\p{L}\p{N}-]', unicode: true), ''),
    );
    String? best;
    for (final w in words) {
      if (w.length > 4 && w.length >= (best?.length ?? 0)) best = w;
    }
    return best;
  }
}

/// Lista o que um documento automático não cumpre. Vazia quando está tudo certo.
List<String> compositionProblems(ShotDocument d, TextMeasurer measurer) {
  final w = d.format.width.toDouble(), h = d.format.height.toDouble();
  final canvas = NRect(0, 0, w, h);
  final out = <String>[];
  final texts = [
    for (final t in d.texts.where((t) => t.visible)) (t, measurer.measure(t, w, h)),
  ];
  var area = 0.0;
  for (final (t, m) in texts) {
    area += m.area;
    if (!canvas.contains(m.bounds, 0.5)) out.add('texto fora da área');
    if (!m.wordsIntact) out.add('palavra cortada');
    final bg = backgroundColors(d.background);
    if (minContrast(t.color, bg) < minTextContrast ||
        (t.emphasis != null && minContrast(t.emphasisColor, bg) < minTextContrast)) {
      out.add('contraste baixo');
    }
    for (final s in d.screenshots) {
      if (ScreenshotGeometry(s, w, h).outerBounds.overlaps(m.bounds)) {
        out.add('texto sobre o aparelho');
      }
    }
  }
  if (area > maxTextAreaFraction * w * h) out.add('texto acima de 20%');
  for (final l in d.layers.whereType<HighlightLayer>()) {
    final s = d.screenshot(l.targetId);
    if (s == null) continue;
    final g = ScreenshotGeometry(s, w, h);
    if (g.upscale > maxUpscale + 1e-6) out.add('print ampliado demais');
    final focus = g.regionBounds(l.region);
    if (!canvas.contains(focus, 1)) out.add('região principal fora da área');
    final callout = l.effect == HighlightEffect.zoom
        ? zoomCalloutRect(g, l.region, l.intensity, w, h)
        : focus;
    for (final (_, m) in texts) {
      if (m.bounds.overlaps(callout) || m.bounds.overlaps(focus)) {
        out.add('texto sobre a região principal');
      }
    }
    // Nenhum outro aparelho pode ficar por cima da região.
    final at = d.layers.indexWhere((x) => x.id == s.id);
    for (final o in d.layers.skip(at + 1).whereType<ScreenshotLayer>()) {
      if (ScreenshotGeometry(o, w, h).outerBounds.overlaps(focus)) {
        out.add('região principal coberta');
      }
    }
  }
  return out;
}

/// Ponto de partida neutro do modo manual.
ShotDocument neutralDocument({
  required ComposeSource source,
  required StoreFormat format,
  required String title,
  required TextMeasurer measurer,
}) {
  final composer = AutoComposer(measurer);
  final bare = ComposeSource(
    id: source.id,
    assetId: source.assetId,
    width: source.width,
    height: source.height,
    analysis: source.analysis,
    phrases: [title],
  );
  const style = SetStyle(
    hue: 4.6,
    chroma: 0.01,
    light: true,
    fontFamily: 'Poppins',
    weight: 700,
    frameColor: 0xff17171b,
    pattern: null,
    angle: 90,
    brand: 0xff555555,
  );
  final doc = composer._build(
    bare, style, TemplateKind.minimal, format, 0, 1, 0, null, true,
  );
  return doc.copyWith(
    template: 'neutral',
    layers: [
      for (final l in doc.layers)
        if (l is TextLayer)
          l.copyWith(suggestions: source.phrases)
        else if (l is! HighlightLayer && l is! BlurLayer)
          l,
    ],
  );
}
