/// Visão computacional clássica: funções puras sobre uma versão reduzida do
/// print (até 480 px no maior lado).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../../../core/color_math.dart';
import '../../../core/geometry.dart';
import '../../imaging/domain/image_core.dart';
import '../../imaging/domain/pixel_ops.dart';
import 'content_analysis.dart';
import 'screen_analysis.dart';

/// Medidas de um bloco usadas na pontuação, todas de 0 a 1.
class BlockFeatures {
  const BlockFeatures({
    required this.kind,
    required this.rect,
    required this.contrast,
    required this.variety,
    this.texts = 0,
  });

  final BlockKind kind;
  final NRect rect;

  /// Diferença de cor em relação ao fundo da tela.
  final double contrast;

  /// Quantidade de cores distintas, alta em fotos e gráficos.
  final double variety;
  final int texts;
}

/// Pontuação de um bloco como candidato a região principal.
double scoreBlock(BlockFeatures f) {
  final area = f.rect.area;
  // Preferência por blocos entre 8% e 35% da tela.
  final size = area < 0.08
      ? area / 0.08
      : area <= 0.35
      ? 1.0
      : math.max(0.0, 1 - (area - 0.35) / 0.4);
  final centered = 1 - ((f.rect.cx - 0.5).abs() * 2).clamp(0.0, 1.0);
  // O olhar cai um pouco acima do meio.
  final vertical = 1 - ((f.rect.cy - 0.4).abs() / 0.6).clamp(0.0, 1.0);
  final kind = switch (f.kind) {
    BlockKind.image => 1.0,
    BlockKind.card => 0.9,
    BlockKind.button => 0.55,
    BlockKind.listItem => 0.5,
    BlockKind.text => 0.3,
  };
  final text = math.min(1.0, f.texts / 3);
  return kind * 0.28 +
      size * 0.30 +
      vertical * 0.14 +
      centered * 0.08 +
      f.contrast.clamp(0.0, 1.0) * 0.10 +
      f.variety.clamp(0.0, 1.0) * 0.05 +
      text * 0.05;
}

class SystemBars {
  const SystemBars({
    this.status = 0,
    this.navigation = 0,
    this.statusColor = 0xffffffff,
    this.busy = false,
  });
  final double status, navigation;
  final Argb statusColor;
  final bool busy;
}

int _diff(Uint8List d, int i, Argb c) => math.max(
  (d[i] - redOf(c)).abs(),
  math.max((d[i + 1] - greenOf(c)).abs(), (d[i + 2] - blueOf(c)).abs()),
);

Argb _commonColor(RgbaImage im, int y0, int y1) {
  final count = <int, int>{};
  var best = 0xffffffff, top = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = 0; x < im.width; x++) {
      final c = im.pixel(x, y) | 0xff000000;
      final n = count[c] = (count[c] ?? 0) + 1;
      if (n > top) {
        top = n;
        best = c;
      }
    }
  }
  return best;
}

/// Localiza as barras do sistema em prints verticais de celular ou tablet.
SystemBars detectSystemBars(RgbaImage im) {
  final w = im.width, h = im.height;
  if (h <= w) return const SystemBars();
  final top = math.max(4, (h * 0.065).round());
  final color = _commonColor(im, 0, top);

  bool ink(int x, int y, Argb c) => _diff(im.data, (y * w + x) * 4, c) > 40;
  bool rowInk(int y, Argb c) {
    for (var x = 0; x < w; x++) {
      if (ink(x, y, c)) return true;
    }
    return false;
  }

  var status = 0.0;
  var busy = false;
  var y0 = 0;
  while (y0 < top && !rowInk(y0, color)) {
    y0++;
  }
  var y1 = y0;
  while (y1 < top && rowInk(y1, color)) {
    y1++;
  }
  final height = y1 - y0;
  if (y0 < h * 0.04 && height >= 2 && height <= h * 0.035 && y1 < top) {
    // Agrupa a tinta em colunas: relógio, ícones, bateria.
    final groups = <(int, int)>[];
    final gap = math.max(2, (w * 0.018).round());
    var last = -1000;
    for (var x = 0; x < w; x++) {
      var any = false;
      for (var y = y0; y < y1 && !any; y++) {
        any = ink(x, y, color);
      }
      if (!any) continue;
      if (x - last > gap) {
        groups.add((x, x));
      } else {
        groups.last = (groups.last.$1, x);
      }
      last = x;
    }
    final small = groups.every((g) => g.$2 - g.$1 < w * 0.4);
    final left = groups.where((g) => g.$2 < w * 0.45).length;
    final right = groups.where((g) => g.$1 > w * 0.6).length;
    if (small && left > 0 && right > 0) {
      status = math.min(0.06, (y1 + math.max(2, y0)) / h);
      busy = left > 1;
    }
  }

  var navigation = 0.0;
  final from = h - math.max<int>(4, (h * 0.045).round());
  final navColor = _commonColor(im, from, h);
  final mask = Uint8List(w * (h - from));
  for (var y = from; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (ink(x, y, navColor)) mask[(y - from) * w + x] = 1;
    }
  }
  final marks = connectedComponents(mask, w, h - from, minCount: 3)
      .where((c) => c.y > 0)
      .toList();
  final pill =
      marks.length == 1 &&
      marks.single.w > w * 0.18 &&
      marks.single.w < w * 0.5 &&
      marks.single.h <= math.max(3, h * 0.012) &&
      (marks.single.x + marks.single.w / 2 - w / 2).abs() < w * 0.05;
  if (pill) {
    navigation = (h - from - marks.single.y + math.max(2, marks.single.h)) / h;
  }
  return SystemBars(
    status: status,
    navigation: navigation,
    statusColor: color,
    busy: busy,
  );
}

/// Acha cartões, botões, itens e imagens como áreas que diferem do fundo.
List<BlockFeatures> detectBlocks(
  RgbaImage im,
  Argb background,
  SystemBars bars,
  List<OcrText> texts,
) {
  final w = im.width, h = im.height;
  final y0 = (bars.status * h).ceil(), y1 = h - (bars.navigation * h).ceil();
  final mask = Uint8List(w * h);
  for (var y = y0; y < y1; y++) {
    for (var x = 0; x < w; x++) {
      if (_diff(im.data, (y * w + x) * 4, background) > 7) mask[y * w + x] = 1;
    }
  }
  final raw = <BlockFeatures>[];
  for (final c in connectedComponents(mask, w, h, minCount: 24)) {
    final rect = NRect(c.x / w, c.y / h, c.w / w, c.h / h);
    if (rect.w < 0.12 || rect.h < 0.02 || rect.area > 0.75) continue;
    final colors = <int>{};
    final tally = <int, int>{};
    var sum = 0, n = 0;
    final step = math.max(1, math.sqrt(c.w * c.h / 1500).floor());
    for (var y = c.y; y < c.y + c.h; y += step) {
      for (var x = c.x; x < c.x + c.w; x += step) {
        final i = (y * w + x) * 4;
        final d = im.data;
        final q = (d[i] >> 5) << 6 | (d[i + 1] >> 5) << 3 | (d[i + 2] >> 5);
        colors.add(q);
        final exact = im.pixel(x, y);
        tally[exact] = (tally[exact] ?? 0) + 1;
        sum += _diff(d, i, background);
        n++;
      }
    }
    final fillRatio = c.count / (c.w * c.h);
    if (fillRatio < 0.35) continue;
    final main = tally.entries.reduce((a, b) => b.value > a.value ? b : a);
    final flat = main.value / n;
    final chroma = OkLab.fromArgb(main.key).chroma;
    final variety = (colors.length / 40).clamp(0.0, 1.0);
    final kind = variety > 0.35 && flat < 0.35
        ? BlockKind.image
        : rect.h < 0.09 && rect.w >= 0.2 && flat > 0.5 && chroma > 0.07
        ? BlockKind.button
        : rect.w > 0.65 && rect.h < 0.12
        ? BlockKind.listItem
        : rect.h >= 0.06 && rect.w >= 0.25
        ? BlockKind.card
        : null;
    if (kind == null) continue;
    raw.add(
      BlockFeatures(
        kind: kind,
        rect: rect,
        contrast: sum / n / 128,
        variety: variety,
        texts: texts.where((t) => rect.contains(t.rect, 0.01)).length,
      ),
    );
  }
  // Uma lista só existe com itens repetidos; sozinho, o item é um cartão.
  final items = raw.where((b) => b.kind == BlockKind.listItem).length;
  return [
    for (final b in raw)
      b.kind == BlockKind.listItem && items < 3
          ? BlockFeatures(
              kind: BlockKind.card,
              rect: b.rect,
              contrast: b.contrast,
              variety: b.variety,
              texts: b.texts,
            )
          : b,
  ];
}

/// Ajusta o bloco escolhido a um tamanho que faz sentido destacar.
NRect _focusRect(NRect r, SystemBars bars) {
  var out = r.inflate(0.012, 0.006);
  if (out.w < 0.3) out = NRect.centered(out.cx, out.cy, 0.3, out.h);
  if (out.h < 0.06) out = NRect.centered(out.cx, out.cy, out.w, 0.06);
  if (out.h > 0.42) out = NRect(out.x, out.y, out.w, 0.42);
  final c = out.clampUnit();
  final top = math.max(c.y, bars.status);
  final bottom = math.min(math.max(c.bottom, top + 0.06), 1 - bars.navigation);
  return NRect.ltrb(c.x, top, c.right, bottom);
}

/// Junta cores, barras, blocos e textos em uma análise completa.
ScreenAnalysis buildAnalysis({
  required RgbaImage image,
  required int sourceWidth,
  required int sourceHeight,
  required List<PaletteEntry> palette,
  required List<OcrText> texts,
  required bool ocrAvailable,
}) {
  final colors = palette.isEmpty
      ? const [PaletteEntry(0xffffffff, 1)]
      : palette;
  var light = 0.0, accentScore = -1.0;
  var accent = colors.first.color;
  for (final p in colors) {
    final lab = OkLab.fromArgb(p.color);
    light += lab.l * p.weight;
    final s = lab.chroma * math.pow(p.weight, 0.25);
    if (p.weight > 0.004 && s > accentScore) {
      accentScore = s;
      accent = p.color;
    }
  }
  final bars = detectSystemBars(image);
  final carrier = texts.any(
    (t) => t.rect.cy < math.max(bars.status, 0.03) && !isSystemBarText(t.text),
  );

  final features = detectBlocks(image, colors.first.color, bars, texts);
  final blocks = [
    for (final f in features)
      UiBlock(kind: f.kind, rect: f.rect, score: scoreBlock(f)),
    for (final t in texts)
      if (t.rect.cy > bars.status)
        UiBlock(
          kind: BlockKind.text,
          rect: t.rect.clampUnit(0.001),
          score: scoreBlock(
            BlockFeatures(
              kind: BlockKind.text,
              rect: t.rect,
              contrast: 0.5,
              variety: 0,
              texts: 1,
            ),
          ),
        ),
  ]..sort((a, b) => b.score.compareTo(a.score));

  UiBlock? best;
  for (final b in blocks) {
    if (b.kind != BlockKind.text) {
      best = b;
      break;
    }
  }
  if (best == null) {
    // Sem blocos: usa o maior texto da tela.
    for (final b in blocks) {
      if (best == null || b.rect.h > best.rect.h) best = b;
    }
  }
  final (focus, reason) = best == null
      ? (const NRect(0.08, 0.3, 0.84, 0.28), FocusReason.center)
      : (
          _focusRect(best.rect, bars),
          switch (best.kind) {
            BlockKind.image => FocusReason.image,
            BlockKind.card => FocusReason.card,
            BlockKind.button => FocusReason.button,
            BlockKind.listItem => FocusReason.listItem,
            BlockKind.text => FocusReason.headline,
          },
        );

  return ScreenAnalysis(
    width: sourceWidth,
    height: sourceHeight,
    dark: light < 0.5,
    palette: [for (final p in colors) PaletteColor(p.color, p.weight)],
    accent: accent,
    statusBar: bars.status,
    navigationBar: bars.navigation,
    statusBarColor: bars.statusColor,
    statusBarBusy: bars.status > 0 && (bars.busy || carrier),
    blocks: blocks,
    texts: texts,
    focus: focus,
    focusReason: reason,
    type: classifyScreen(texts.map((t) => t.text), features.map((f) => f.kind)),
    sensitive: findSensitive(texts),
    ocrAvailable: ocrAvailable,
  );
}
