// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_analysis.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UiBlock _$UiBlockFromJson(Map<String, dynamic> json) => _UiBlock(
  kind: $enumDecode(_$BlockKindEnumMap, json['kind']),
  rect: NRect.fromJson(json['rect'] as Map<String, dynamic>),
  score: (json['score'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$UiBlockToJson(_UiBlock instance) => <String, dynamic>{
  'kind': _$BlockKindEnumMap[instance.kind]!,
  'rect': instance.rect.toJson(),
  'score': instance.score,
};

const _$BlockKindEnumMap = {
  BlockKind.card: 'card',
  BlockKind.button: 'button',
  BlockKind.listItem: 'listItem',
  BlockKind.image: 'image',
  BlockKind.text: 'text',
};

_OcrText _$OcrTextFromJson(Map<String, dynamic> json) => _OcrText(
  rect: NRect.fromJson(json['rect'] as Map<String, dynamic>),
  text: json['text'] as String,
  confidence: (json['confidence'] as num).toDouble(),
);

Map<String, dynamic> _$OcrTextToJson(_OcrText instance) => <String, dynamic>{
  'rect': instance.rect.toJson(),
  'text': instance.text,
  'confidence': instance.confidence,
};

_SensitiveSpot _$SensitiveSpotFromJson(Map<String, dynamic> json) =>
    _SensitiveSpot(
      kind: $enumDecode(_$SensitiveKindEnumMap, json['kind']),
      rect: NRect.fromJson(json['rect'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SensitiveSpotToJson(_SensitiveSpot instance) =>
    <String, dynamic>{
      'kind': _$SensitiveKindEnumMap[instance.kind]!,
      'rect': instance.rect.toJson(),
    };

const _$SensitiveKindEnumMap = {
  SensitiveKind.email: 'email',
  SensitiveKind.phone: 'phone',
  SensitiveKind.cpf: 'cpf',
};

_PaletteColor _$PaletteColorFromJson(Map<String, dynamic> json) =>
    _PaletteColor(
      (json['color'] as num).toInt(),
      (json['weight'] as num).toDouble(),
    );

Map<String, dynamic> _$PaletteColorToJson(_PaletteColor instance) =>
    <String, dynamic>{'color': instance.color, 'weight': instance.weight};

_ScreenAnalysis _$ScreenAnalysisFromJson(Map<String, dynamic> json) =>
    _ScreenAnalysis(
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      dark: json['dark'] as bool,
      palette: (json['palette'] as List<dynamic>)
          .map((e) => PaletteColor.fromJson(e as Map<String, dynamic>))
          .toList(),
      accent: (json['accent'] as num).toInt(),
      statusBar: (json['statusBar'] as num?)?.toDouble() ?? 0.0,
      navigationBar: (json['navigationBar'] as num?)?.toDouble() ?? 0.0,
      statusBarColor: (json['statusBarColor'] as num?)?.toInt() ?? 0xffffffff,
      statusBarBusy: json['statusBarBusy'] as bool? ?? false,
      blocks:
          (json['blocks'] as List<dynamic>?)
              ?.map((e) => UiBlock.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <UiBlock>[],
      texts:
          (json['texts'] as List<dynamic>?)
              ?.map((e) => OcrText.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OcrText>[],
      focus: NRect.fromJson(json['focus'] as Map<String, dynamic>),
      focusReason: $enumDecode(_$FocusReasonEnumMap, json['focusReason']),
      type:
          $enumDecodeNullable(_$ScreenTypeEnumMap, json['type']) ??
          ScreenType.other,
      sensitive:
          (json['sensitive'] as List<dynamic>?)
              ?.map((e) => SensitiveSpot.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <SensitiveSpot>[],
      ocrAvailable: json['ocrAvailable'] as bool? ?? true,
    );

Map<String, dynamic> _$ScreenAnalysisToJson(_ScreenAnalysis instance) =>
    <String, dynamic>{
      'width': instance.width,
      'height': instance.height,
      'dark': instance.dark,
      'palette': instance.palette.map((e) => e.toJson()).toList(),
      'accent': instance.accent,
      'statusBar': instance.statusBar,
      'navigationBar': instance.navigationBar,
      'statusBarColor': instance.statusBarColor,
      'statusBarBusy': instance.statusBarBusy,
      'blocks': instance.blocks.map((e) => e.toJson()).toList(),
      'texts': instance.texts.map((e) => e.toJson()).toList(),
      'focus': instance.focus.toJson(),
      'focusReason': _$FocusReasonEnumMap[instance.focusReason]!,
      'type': _$ScreenTypeEnumMap[instance.type]!,
      'sensitive': instance.sensitive.map((e) => e.toJson()).toList(),
      'ocrAvailable': instance.ocrAvailable,
    };

const _$FocusReasonEnumMap = {
  FocusReason.image: 'image',
  FocusReason.card: 'card',
  FocusReason.button: 'button',
  FocusReason.listItem: 'listItem',
  FocusReason.headline: 'headline',
  FocusReason.center: 'center',
};

const _$ScreenTypeEnumMap = {
  ScreenType.login: 'login',
  ScreenType.home: 'home',
  ScreenType.list: 'list',
  ScreenType.detail: 'detail',
  ScreenType.map: 'map',
  ScreenType.chat: 'chat',
  ScreenType.profile: 'profile',
  ScreenType.cart: 'cart',
  ScreenType.chart: 'chart',
  ScreenType.settings: 'settings',
  ScreenType.other: 'other',
};
