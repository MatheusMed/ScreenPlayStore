// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shot_document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShadowSpec _$ShadowSpecFromJson(Map<String, dynamic> json) => _ShadowSpec(
  color: (json['color'] as num?)?.toInt() ?? 0x66000000,
  blur: (json['blur'] as num?)?.toDouble() ?? 0.02,
  dx: (json['dx'] as num?)?.toDouble() ?? 0.0,
  dy: (json['dy'] as num?)?.toDouble() ?? 0.012,
);

Map<String, dynamic> _$ShadowSpecToJson(_ShadowSpec instance) =>
    <String, dynamic>{
      'color': instance.color,
      'blur': instance.blur,
      'dx': instance.dx,
      'dy': instance.dy,
    };

_CleanStatusBar _$CleanStatusBarFromJson(Map<String, dynamic> json) =>
    _CleanStatusBar(
      height: (json['height'] as num).toDouble(),
      background: (json['background'] as num).toInt(),
      foreground: (json['foreground'] as num).toInt(),
      time: json['time'] as String? ?? '9:41',
    );

Map<String, dynamic> _$CleanStatusBarToJson(_CleanStatusBar instance) =>
    <String, dynamic>{
      'height': instance.height,
      'background': instance.background,
      'foreground': instance.foreground,
      'time': instance.time,
    };

SolidBackground _$SolidBackgroundFromJson(Map<String, dynamic> json) =>
    SolidBackground(
      color: (json['color'] as num).toInt(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$SolidBackgroundToJson(SolidBackground instance) =>
    <String, dynamic>{'color': instance.color, 'type': instance.$type};

GradientBackground _$GradientBackgroundFromJson(Map<String, dynamic> json) =>
    GradientBackground(
      colors: (json['colors'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      angle: (json['angle'] as num?)?.toDouble() ?? 90.0,
      slice: (json['slice'] as num?)?.toInt() ?? 0,
      slices: (json['slices'] as num?)?.toInt() ?? 1,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$GradientBackgroundToJson(GradientBackground instance) =>
    <String, dynamic>{
      'colors': instance.colors,
      'angle': instance.angle,
      'slice': instance.slice,
      'slices': instance.slices,
      'type': instance.$type,
    };

PatternBackground _$PatternBackgroundFromJson(Map<String, dynamic> json) =>
    PatternBackground(
      kind: $enumDecode(_$PatternKindEnumMap, json['kind']),
      color: (json['color'] as num).toInt(),
      foreground: (json['foreground'] as num).toInt(),
      scale: (json['scale'] as num?)?.toDouble() ?? 0.08,
      slice: (json['slice'] as num?)?.toInt() ?? 0,
      slices: (json['slices'] as num?)?.toInt() ?? 1,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$PatternBackgroundToJson(PatternBackground instance) =>
    <String, dynamic>{
      'kind': _$PatternKindEnumMap[instance.kind]!,
      'color': instance.color,
      'foreground': instance.foreground,
      'scale': instance.scale,
      'slice': instance.slice,
      'slices': instance.slices,
      'type': instance.$type,
    };

const _$PatternKindEnumMap = {
  PatternKind.dots: 'dots',
  PatternKind.grid: 'grid',
  PatternKind.diagonal: 'diagonal',
  PatternKind.circles: 'circles',
  PatternKind.waves: 'waves',
};

ImageBackground _$ImageBackgroundFromJson(Map<String, dynamic> json) =>
    ImageBackground(
      assetId: json['assetId'] as String,
      blur: (json['blur'] as num?)?.toDouble() ?? 0.0,
      dim: (json['dim'] as num?)?.toDouble() ?? 0.0,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$ImageBackgroundToJson(ImageBackground instance) =>
    <String, dynamic>{
      'assetId': instance.assetId,
      'blur': instance.blur,
      'dim': instance.dim,
      'type': instance.$type,
    };

ScreenshotLayer _$ScreenshotLayerFromJson(Map<String, dynamic> json) =>
    ScreenshotLayer(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      sourceWidth: (json['sourceWidth'] as num).toInt(),
      sourceHeight: (json['sourceHeight'] as num).toInt(),
      cx: (json['cx'] as num?)?.toDouble() ?? 0.5,
      cy: (json['cy'] as num?)?.toDouble() ?? 0.5,
      width: (json['width'] as num?)?.toDouble() ?? 0.7,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      crop: json['crop'] == null
          ? NRect.full
          : NRect.fromJson(json['crop'] as Map<String, dynamic>),
      frame:
          $enumDecodeNullable(_$FrameKindEnumMap, json['frame']) ??
          FrameKind.phone,
      frameColor: (json['frameColor'] as num?)?.toInt() ?? 0xff1b1b1f,
      cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 0.09,
      shadow: json['shadow'] == null
          ? null
          : ShadowSpec.fromJson(json['shadow'] as Map<String, dynamic>),
      statusBar: json['statusBar'] == null
          ? null
          : CleanStatusBar.fromJson(json['statusBar'] as Map<String, dynamic>),
      visible: json['visible'] as bool? ?? true,
      locked: json['locked'] as bool? ?? false,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$ScreenshotLayerToJson(ScreenshotLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetId': instance.assetId,
      'sourceWidth': instance.sourceWidth,
      'sourceHeight': instance.sourceHeight,
      'cx': instance.cx,
      'cy': instance.cy,
      'width': instance.width,
      'rotation': instance.rotation,
      'crop': instance.crop.toJson(),
      'frame': _$FrameKindEnumMap[instance.frame]!,
      'frameColor': instance.frameColor,
      'cornerRadius': instance.cornerRadius,
      'shadow': instance.shadow?.toJson(),
      'statusBar': instance.statusBar?.toJson(),
      'visible': instance.visible,
      'locked': instance.locked,
      'type': instance.$type,
    };

const _$FrameKindEnumMap = {
  FrameKind.none: 'none',
  FrameKind.phone: 'phone',
  FrameKind.tablet: 'tablet',
  FrameKind.laptop: 'laptop',
};

TextLayer _$TextLayerFromJson(Map<String, dynamic> json) => TextLayer(
  id: json['id'] as String,
  text: json['text'] as String,
  rect: NRect.fromJson(json['rect'] as Map<String, dynamic>),
  fontFamily: json['fontFamily'] as String? ?? 'Poppins',
  fontSize: (json['fontSize'] as num?)?.toDouble() ?? 0.08,
  weight: (json['weight'] as num?)?.toInt() ?? 700,
  color: (json['color'] as num?)?.toInt() ?? 0xffffffff,
  align:
      $enumDecodeNullable(_$TextAlignmentEnumMap, json['align']) ??
      TextAlignment.center,
  letterSpacing: (json['letterSpacing'] as num?)?.toDouble() ?? 0.0,
  lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.15,
  rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
  shadow: json['shadow'] == null
      ? null
      : ShadowSpec.fromJson(json['shadow'] as Map<String, dynamic>),
  emphasis: json['emphasis'] as String?,
  emphasisColor: (json['emphasisColor'] as num?)?.toInt() ?? 0xffffd54f,
  suggestions:
      (json['suggestions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  visible: json['visible'] as bool? ?? true,
  locked: json['locked'] as bool? ?? false,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$TextLayerToJson(TextLayer instance) => <String, dynamic>{
  'id': instance.id,
  'text': instance.text,
  'rect': instance.rect.toJson(),
  'fontFamily': instance.fontFamily,
  'fontSize': instance.fontSize,
  'weight': instance.weight,
  'color': instance.color,
  'align': _$TextAlignmentEnumMap[instance.align]!,
  'letterSpacing': instance.letterSpacing,
  'lineHeight': instance.lineHeight,
  'rotation': instance.rotation,
  'shadow': instance.shadow?.toJson(),
  'emphasis': instance.emphasis,
  'emphasisColor': instance.emphasisColor,
  'suggestions': instance.suggestions,
  'visible': instance.visible,
  'locked': instance.locked,
  'type': instance.$type,
};

const _$TextAlignmentEnumMap = {
  TextAlignment.left: 'left',
  TextAlignment.center: 'center',
  TextAlignment.right: 'right',
};

HighlightLayer _$HighlightLayerFromJson(Map<String, dynamic> json) =>
    HighlightLayer(
      id: json['id'] as String,
      targetId: json['targetId'] as String,
      region: NRect.fromJson(json['region'] as Map<String, dynamic>),
      effect:
          $enumDecodeNullable(_$HighlightEffectEnumMap, json['effect']) ??
          HighlightEffect.outline,
      intensity: (json['intensity'] as num?)?.toDouble() ?? 0.6,
      color: (json['color'] as num?)?.toInt() ?? 0xffffffff,
      visible: json['visible'] as bool? ?? true,
      locked: json['locked'] as bool? ?? false,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$HighlightLayerToJson(HighlightLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'targetId': instance.targetId,
      'region': instance.region.toJson(),
      'effect': _$HighlightEffectEnumMap[instance.effect]!,
      'intensity': instance.intensity,
      'color': instance.color,
      'visible': instance.visible,
      'locked': instance.locked,
      'type': instance.$type,
    };

const _$HighlightEffectEnumMap = {
  HighlightEffect.zoom: 'zoom',
  HighlightEffect.outline: 'outline',
  HighlightEffect.shadow: 'shadow',
  HighlightEffect.glow: 'glow',
  HighlightEffect.dim: 'dim',
};

ShapeLayer _$ShapeLayerFromJson(Map<String, dynamic> json) => ShapeLayer(
  id: json['id'] as String,
  kind: $enumDecode(_$ShapeKindEnumMap, json['kind']),
  rect: NRect.fromJson(json['rect'] as Map<String, dynamic>),
  color: (json['color'] as num?)?.toInt() ?? 0xffffffff,
  filled: json['filled'] as bool? ?? true,
  strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 0.008,
  rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
  label: json['label'] as String? ?? '',
  labelColor: (json['labelColor'] as num?)?.toInt() ?? 0xff000000,
  visible: json['visible'] as bool? ?? true,
  locked: json['locked'] as bool? ?? false,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$ShapeLayerToJson(ShapeLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$ShapeKindEnumMap[instance.kind]!,
      'rect': instance.rect.toJson(),
      'color': instance.color,
      'filled': instance.filled,
      'strokeWidth': instance.strokeWidth,
      'rotation': instance.rotation,
      'label': instance.label,
      'labelColor': instance.labelColor,
      'visible': instance.visible,
      'locked': instance.locked,
      'type': instance.$type,
    };

const _$ShapeKindEnumMap = {
  ShapeKind.rectangle: 'rectangle',
  ShapeKind.ellipse: 'ellipse',
  ShapeKind.line: 'line',
  ShapeKind.arrow: 'arrow',
  ShapeKind.badge: 'badge',
};

BlurLayer _$BlurLayerFromJson(Map<String, dynamic> json) => BlurLayer(
  id: json['id'] as String,
  targetId: json['targetId'] as String,
  region: NRect.fromJson(json['region'] as Map<String, dynamic>),
  intensity: (json['intensity'] as num?)?.toDouble() ?? 0.7,
  visible: json['visible'] as bool? ?? true,
  locked: json['locked'] as bool? ?? false,
  $type: json['type'] as String?,
);

Map<String, dynamic> _$BlurLayerToJson(BlurLayer instance) => <String, dynamic>{
  'id': instance.id,
  'targetId': instance.targetId,
  'region': instance.region.toJson(),
  'intensity': instance.intensity,
  'visible': instance.visible,
  'locked': instance.locked,
  'type': instance.$type,
};

_ShotDocument _$ShotDocumentFromJson(Map<String, dynamic> json) =>
    _ShotDocument(
      version: (json['version'] as num?)?.toInt() ?? currentDocumentVersion,
      id: json['id'] as String,
      format: $enumDecode(_$StoreFormatEnumMap, json['format']),
      background: ShotBackground.fromJson(
        json['background'] as Map<String, dynamic>,
      ),
      layers:
          (json['layers'] as List<dynamic>?)
              ?.map((e) => ShotLayer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ShotLayer>[],
      template: json['template'] as String? ?? '',
    );

Map<String, dynamic> _$ShotDocumentToJson(_ShotDocument instance) =>
    <String, dynamic>{
      'version': instance.version,
      'id': instance.id,
      'format': _$StoreFormatEnumMap[instance.format]!,
      'background': instance.background.toJson(),
      'layers': instance.layers.map((e) => e.toJson()).toList(),
      'template': instance.template,
    };

const _$StoreFormatEnumMap = {
  StoreFormat.phonePortrait: 'phonePortrait',
  StoreFormat.phoneLandscape: 'phoneLandscape',
  StoreFormat.tablet7Portrait: 'tablet7Portrait',
  StoreFormat.tablet7Landscape: 'tablet7Landscape',
  StoreFormat.tablet10Portrait: 'tablet10Portrait',
  StoreFormat.tablet10Landscape: 'tablet10Landscape',
  StoreFormat.chromebook: 'chromebook',
};
