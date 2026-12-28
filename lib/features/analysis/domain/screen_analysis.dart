import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/geometry.dart';

part 'screen_analysis.freezed.dart';
part 'screen_analysis.g.dart';

enum ScreenType {
  login,
  home,
  list,
  detail,
  map,
  chat,
  profile,
  cart,
  chart,
  settings,
  other,
}

enum SensitiveKind { email, phone, cpf }

enum BlockKind { card, button, listItem, image, text }

/// Por que a região principal foi escolhida.
enum FocusReason { image, card, button, listItem, headline, center }

@freezed
abstract class UiBlock with _$UiBlock {
  const factory UiBlock({
    required BlockKind kind,
    required NRect rect,
    @Default(0.0) double score,
  }) = _UiBlock;

  factory UiBlock.fromJson(Map<String, dynamic> json) =>
      _$UiBlockFromJson(json);
}

@freezed
abstract class OcrText with _$OcrText {
  const factory OcrText({
    required NRect rect,
    required String text,
    required double confidence,
  }) = _OcrText;

  factory OcrText.fromJson(Map<String, dynamic> json) =>
      _$OcrTextFromJson(json);
}

@freezed
abstract class SensitiveSpot with _$SensitiveSpot {
  const factory SensitiveSpot({
    required SensitiveKind kind,
    required NRect rect,
  }) = _SensitiveSpot;

  factory SensitiveSpot.fromJson(Map<String, dynamic> json) =>
      _$SensitiveSpotFromJson(json);
}

@freezed
abstract class PaletteColor with _$PaletteColor {
  const factory PaletteColor(int color, double weight) = _PaletteColor;

  factory PaletteColor.fromJson(Map<String, dynamic> json) =>
      _$PaletteColorFromJson(json);
}

/// Tudo o que se sabe de um print. Regiões em coordenadas de 0 a 1.
@freezed
abstract class ScreenAnalysis with _$ScreenAnalysis {
  const ScreenAnalysis._();

  const factory ScreenAnalysis({
    required int width,
    required int height,
    required bool dark,
    required List<PaletteColor> palette,

    /// Cor de destaque, a mais viva entre as relevantes.
    required int accent,

    /// Faixas das barras do sistema, em fração da altura (0 = ausente).
    @Default(0.0) double statusBar,
    @Default(0.0) double navigationBar,
    @Default(0xffffffff) int statusBarColor,

    /// Há notificações ou nome de operadora na barra de status.
    @Default(false) bool statusBarBusy,
    @Default(<UiBlock>[]) List<UiBlock> blocks,
    @Default(<OcrText>[]) List<OcrText> texts,
    required NRect focus,
    required FocusReason focusReason,
    @Default(ScreenType.other) ScreenType type,
    @Default(<SensitiveSpot>[]) List<SensitiveSpot> sensitive,

    /// Falso quando o OCR falhou e só a análise clássica foi usada.
    @Default(true) bool ocrAvailable,
  }) = _ScreenAnalysis;

  factory ScreenAnalysis.fromJson(Map<String, dynamic> json) =>
      _$ScreenAnalysisFromJson(json);

  bool get isPortrait => height >= width;
  double get aspect => width / height;
}
