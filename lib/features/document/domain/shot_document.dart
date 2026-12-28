import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/geometry.dart';
import '../../specs/domain/play_store_specs.dart';

part 'shot_document.freezed.dart';
part 'shot_document.g.dart';

/// Versão atual do formato salvo. Ver `document_migration.dart`.
const currentDocumentVersion = 2;

enum FrameKind { none, phone, tablet, laptop }

enum PatternKind { dots, grid, diagonal, circles, waves }

enum HighlightEffect { zoom, outline, shadow, glow, dim }

enum ShapeKind { rectangle, ellipse, line, arrow, badge }

enum TextAlignment { left, center, right }

/// Sombra. Distâncias relativas à largura da imagem final.
@freezed
abstract class ShadowSpec with _$ShadowSpec {
  const factory ShadowSpec({
    @Default(0x66000000) int color,
    @Default(0.02) double blur,
    @Default(0.0) double dx,
    @Default(0.012) double dy,
  }) = _ShadowSpec;

  factory ShadowSpec.fromJson(Map<String, dynamic> json) =>
      _$ShadowSpecFromJson(json);
}

/// Barra de status limpa, desenhada em vetor sobre a original.
@freezed
abstract class CleanStatusBar with _$CleanStatusBar {
  const factory CleanStatusBar({
    /// Altura da barra em relação à altura do print.
    required double height,
    required int background,
    required int foreground,
    @Default('9:41') String time,
  }) = _CleanStatusBar;

  factory CleanStatusBar.fromJson(Map<String, dynamic> json) =>
      _$CleanStatusBarFromJson(json);
}

@Freezed(unionKey: 'type')
sealed class ShotBackground with _$ShotBackground {
  const factory ShotBackground.solid({required int color}) = SolidBackground;

  /// [slice] e [slices] recortam uma faixa de um fundo contínuo entre imagens.
  const factory ShotBackground.gradient({
    required List<int> colors,

    /// Ângulo em graus; 0 é da esquerda para a direita e 90 de cima para baixo.
    @Default(90.0) double angle,
    @Default(0) int slice,
    @Default(1) int slices,
  }) = GradientBackground;

  const factory ShotBackground.pattern({
    required PatternKind kind,
    required int color,
    required int foreground,

    /// Tamanho do motivo em relação à largura da imagem.
    @Default(0.08) double scale,
    @Default(0) int slice,
    @Default(1) int slices,
  }) = PatternBackground;

  const factory ShotBackground.image({
    required String assetId,
    @Default(0.0) double blur,

    /// Escurecimento de 0 a 1 para manter a frase legível.
    @Default(0.0) double dim,
  }) = ImageBackground;

  factory ShotBackground.fromJson(Map<String, dynamic> json) =>
      _$ShotBackgroundFromJson(json);
}

@Freezed(unionKey: 'type')
sealed class ShotLayer with _$ShotLayer {
  const ShotLayer._();

  /// Print do aplicativo, com ou sem moldura.
  ///
  /// Guarda só o centro e a largura: a altura sempre sai da proporção do
  /// recorte, portanto o print nunca é esticado.
  const factory ShotLayer.screenshot({
    required String id,
    required String assetId,
    required int sourceWidth,
    required int sourceHeight,
    @Default(0.5) double cx,
    @Default(0.5) double cy,
    @Default(0.7) double width,
    @Default(0.0) double rotation,
    @Default(NRect.full) NRect crop,
    @Default(FrameKind.phone) FrameKind frame,
    @Default(0xff1b1b1f) int frameColor,

    /// Raio dos cantos em relação à largura do conjunto.
    @Default(0.09) double cornerRadius,
    ShadowSpec? shadow,
    CleanStatusBar? statusBar,
    @Default(true) bool visible,
    @Default(false) bool locked,
  }) = ScreenshotLayer;

  const factory ShotLayer.text({
    required String id,
    required String text,

    /// Área disponível; a altura real vem da medição do texto.
    required NRect rect,
    @Default('Poppins') String fontFamily,

    /// Tamanho da fonte em relação à largura da imagem.
    @Default(0.08) double fontSize,
    @Default(700) int weight,
    @Default(0xffffffff) int color,
    @Default(TextAlignment.center) TextAlignment align,
    @Default(0.0) double letterSpacing,
    @Default(1.15) double lineHeight,
    @Default(0.0) double rotation,
    ShadowSpec? shadow,

    /// Palavra destacada com outra cor.
    String? emphasis,
    @Default(0xffffd54f) int emphasisColor,
    @Default(<String>[]) List<String> suggestions,
    @Default(true) bool visible,
    @Default(false) bool locked,
  }) = TextLayer;

  /// Destaque da região principal. [region] fica em coordenadas do print
  /// original, então acompanha o print quando ele é movido.
  const factory ShotLayer.highlight({
    required String id,
    required String targetId,
    required NRect region,
    @Default(HighlightEffect.outline) HighlightEffect effect,
    @Default(0.6) double intensity,
    @Default(0xffffffff) int color,
    @Default(true) bool visible,
    @Default(false) bool locked,
  }) = HighlightLayer;

  const factory ShotLayer.shape({
    required String id,
    required ShapeKind kind,
    required NRect rect,
    @Default(0xffffffff) int color,
    @Default(true) bool filled,

    /// Espessura do traço em relação à largura da imagem.
    @Default(0.008) double strokeWidth,
    @Default(0.0) double rotation,
    @Default('') String label,
    @Default(0xff000000) int labelColor,
    @Default(true) bool visible,
    @Default(false) bool locked,
  }) = ShapeLayer;

  /// Desfoque de área sensível, em coordenadas do print original.
  const factory ShotLayer.blur({
    required String id,
    required String targetId,
    required NRect region,
    @Default(0.7) double intensity,
    @Default(true) bool visible,
    @Default(false) bool locked,
  }) = BlurLayer;

  factory ShotLayer.fromJson(Map<String, dynamic> json) =>
      _$ShotLayerFromJson(json);
}

/// Documento editável. É a única fonte da verdade da prévia e da exportação.
@freezed
abstract class ShotDocument with _$ShotDocument {
  const ShotDocument._();

  const factory ShotDocument({
    @Default(currentDocumentVersion) int version,
    required String id,
    required StoreFormat format,
    required ShotBackground background,
    @Default(<ShotLayer>[]) List<ShotLayer> layers,

    /// Modelo que deu origem ao documento.
    @Default('') String template,
  }) = _ShotDocument;

  factory ShotDocument.fromJson(Map<String, dynamic> json) =>
      _$ShotDocumentFromJson(json);

  ShotLayer? layer(String id) {
    for (final l in layers) {
      if (l.id == id) return l;
    }
    return null;
  }

  ScreenshotLayer? screenshot(String id) => switch (layer(id)) {
    final ScreenshotLayer s => s,
    _ => null,
  };

  Iterable<TextLayer> get texts => layers.whereType<TextLayer>();
  Iterable<ScreenshotLayer> get screenshots =>
      layers.whereType<ScreenshotLayer>();

  ShotDocument replaceLayer(ShotLayer layer) => copyWith(
    layers: [for (final l in layers) l.id == layer.id ? layer : l],
  );

  ShotDocument addLayer(ShotLayer layer) =>
      copyWith(layers: [...layers, layer]);

  /// Remove a camada e tudo o que depende dela (destaques e desfoques).
  ShotDocument removeLayer(String id) => copyWith(
    layers: [
      for (final l in layers)
        if (l.id != id &&
            !(l is HighlightLayer && l.targetId == id) &&
            !(l is BlurLayer && l.targetId == id))
          l,
    ],
  );

  ShotDocument moveLayer(String id, int delta) {
    final i = layers.indexWhere((l) => l.id == id);
    if (i < 0) return this;
    final j = (i + delta).clamp(0, layers.length - 1);
    if (i == j) return this;
    final list = [...layers];
    list.insert(j, list.removeAt(i));
    return copyWith(layers: list);
  }

  /// Identificadores de todas as imagens usadas.
  Set<String> get assetIds => {
    for (final s in screenshots) s.assetId,
    if (background case ImageBackground(:final assetId)) assetId,
  };
}
