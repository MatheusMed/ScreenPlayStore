import 'dart:math' as math;

import '../../../core/color_math.dart';
import '../../../core/geometry.dart';
import '../../document/domain/screenshot_geometry.dart';
import '../../document/domain/shot_document.dart';
import '../../document/domain/text_measurer.dart';
import 'play_store_specs.dart';
import 'text_policy.dart';

enum IssueSeverity { error, warning }

enum IssueCode {
  // Erros: bloqueiam a exportação.
  wrongDimensions,
  sideTooSmall,
  sideTooLarge,
  ratioTooLong,
  hasAlpha,
  unsupportedFile,
  fileTooLarge,
  tooManyImages,
  noScreenshot,
  // Avisos: o usuário decide.
  tooFewImages,
  belowRecommendedCount,
  textTooLarge,
  textOutside,
  lowContrast,
  discouragedTerm,
  textOnLargeScreen,
  phoneShotOnLargeScreen,
  upscaled,
  busyStatusBar,
  personalData,
  analysisDegraded,
}

class StoreIssue {
  const StoreIssue(this.code, this.severity, [this.detail = '']);

  const StoreIssue.error(IssueCode code, [String detail = ''])
    : this(code, IssueSeverity.error, detail);
  const StoreIssue.warning(IssueCode code, [String detail = ''])
    : this(code, IssueSeverity.warning, detail);

  final IssueCode code;
  final IssueSeverity severity;
  final String detail;

  bool get isError => severity == IssueSeverity.error;

  @override
  bool operator ==(Object other) =>
      other is StoreIssue &&
      other.code == code &&
      other.severity == severity &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(code, severity, detail);

  @override
  String toString() => '${severity.name}:${code.name}($detail)';
}

enum ImageFileKind { png, jpeg, other }

/// O que se sabe de um arquivo gerado, lido do próprio cabeçalho.
class ImageFileInfo {
  const ImageFileInfo({
    required this.kind,
    required this.width,
    required this.height,
    required this.bytes,
    required this.hasAlpha,
  });

  final ImageFileKind kind;
  final int width, height, bytes;
  final bool hasAlpha;
}

/// Confere um arquivo final com as regras do formato.
List<StoreIssue> validateFile(ImageFileInfo f, StoreFormat format) {
  final d = format.device;
  final small = math.min(f.width, f.height), big = math.max(f.width, f.height);
  final size = '${f.width}×${f.height}';
  return [
    if (f.kind == ImageFileKind.other)
      const StoreIssue.error(IssueCode.unsupportedFile),
    if (f.width != format.width || f.height != format.height)
      StoreIssue.error(IssueCode.wrongDimensions, size),
    if (small < d.minSide) StoreIssue.error(IssueCode.sideTooSmall, size),
    if (big > d.maxSide) StoreIssue.error(IssueCode.sideTooLarge, size),
    if (big > small * maxSideRatio)
      StoreIssue.error(IssueCode.ratioTooLong, size),
    if (f.hasAlpha) const StoreIssue.error(IssueCode.hasAlpha),
    if (f.bytes > maxFileBytes)
      StoreIssue.error(
        IssueCode.fileTooLarge,
        (f.bytes / (1024 * 1024)).toStringAsFixed(1),
      ),
  ];
}

/// Confere a quantidade de imagens do conjunto.
List<StoreIssue> validateCount(int count, StoreFormat format) {
  final d = format.device;
  if (count > d.maxCount) {
    return [StoreIssue.error(IssueCode.tooManyImages, '${d.maxCount}')];
  }
  if (count < d.minCount) {
    return [StoreIssue.warning(IssueCode.tooFewImages, '${d.minCount}')];
  }
  if (count < d.recommendedCount) {
    return [
      StoreIssue.warning(
        IssueCode.belowRecommendedCount,
        '${d.recommendedCount}',
      ),
    ];
  }
  return const [];
}

/// Cores que podem estar atrás do texto, conforme o fundo.
List<Argb> backgroundColors(ShotBackground bg) => switch (bg) {
  SolidBackground(:final color) => [opaque(color)],
  GradientBackground(:final colors) => [
    for (var i = 0; i < colors.length; i++) ...[
      opaque(colors[i]),
      if (i + 1 < colors.length)
        lerpArgb(opaque(colors[i]), opaque(colors[i + 1]), 0.5),
    ],
  ],
  PatternBackground(:final color, :final foreground) => [
    opaque(color),
    compositeOver(foreground, opaque(color)),
  ],
  // O conteúdo da imagem não é conhecido aqui: considera branco escurecido.
  ImageBackground(:final dim) => [
    lerpArgb(0xffffffff, 0xff000000, dim),
    0xff000000,
  ],
};

/// Fração da imagem ocupada pelos textos visíveis.
double textAreaFraction(ShotDocument doc, TextMeasurer measurer) {
  final w = doc.format.width.toDouble(), h = doc.format.height.toDouble();
  var area = 0.0;
  for (final t in doc.texts) {
    if (t.visible) area += measurer.measure(t, w, h).area;
  }
  for (final l in doc.layers) {
    if (l is ShapeLayer && l.visible && l.label.trim().isNotEmpty) {
      area += l.rect.scale(w, h).area;
    }
  }
  return area / (w * h);
}

/// Avisos e erros de um documento ainda em edição.
List<StoreIssue> validateDocument(ShotDocument doc, TextMeasurer measurer) {
  final w = doc.format.width.toDouble(), h = doc.format.height.toDouble();
  final large = doc.format.device.isLargeScreen;
  final issues = <StoreIssue>[];
  final shots = doc.screenshots.where((s) => s.visible).toList();

  if (shots.isEmpty) {
    issues.add(const StoreIssue.error(IssueCode.noScreenshot));
  }
  var worst = 0.0;
  for (final s in shots) {
    worst = math.max(worst, ScreenshotGeometry(s, w, h).upscale);
  }
  if (worst > maxUpscale) {
    issues.add(
      StoreIssue.warning(IssueCode.upscaled, worst.toStringAsFixed(1)),
    );
  }
  if (large && shots.any((s) => s.sourceHeight > s.sourceWidth * 1.7)) {
    issues.add(const StoreIssue.warning(IssueCode.phoneShotOnLargeScreen));
  }

  final area = textAreaFraction(doc, measurer);
  if (area > maxTextAreaFraction) {
    issues.add(
      StoreIssue.warning(IssueCode.textTooLarge, (area * 100).toStringAsFixed(0)),
    );
  }

  final canvas = NRect(0, 0, w, h);
  final behind = backgroundColors(doc.background);
  var outside = false, low = false, hasText = false;
  final terms = <String>{};
  for (final t in doc.texts) {
    if (!t.visible || t.text.trim().isEmpty) continue;
    hasText = true;
    final b = measurer.measure(t, w, h).bounds;
    final turned = rotatedBounds(b, t.rotation * math.pi / 180, b.cx, b.cy);
    outside |= !canvas.contains(turned, 1);
    final overShot = shots.any(
      (s) => ScreenshotGeometry(s, w, h).outerBounds.overlaps(turned),
    );
    // Sobre um print não há como garantir a cor de trás; só mede no fundo.
    if (!overShot) low |= minContrast(t.color, behind) < minTextContrast;
    terms.addAll(findDiscouragedTerms(t.text).map((m) => m.term));
  }
  for (final l in doc.layers) {
    if (l is ShapeLayer && l.visible && l.label.trim().isNotEmpty) {
      hasText = true;
      terms.addAll(findDiscouragedTerms(l.label).map((m) => m.term));
    }
  }
  if (outside) issues.add(const StoreIssue.warning(IssueCode.textOutside));
  if (low) issues.add(const StoreIssue.warning(IssueCode.lowContrast));
  for (final t in terms) {
    issues.add(StoreIssue.warning(IssueCode.discouragedTerm, t));
  }
  if (large && hasText) {
    issues.add(const StoreIssue.warning(IssueCode.textOnLargeScreen));
  }
  return issues;
}
