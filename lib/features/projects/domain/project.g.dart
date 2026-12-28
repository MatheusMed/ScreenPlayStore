// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppInfo _$AppInfoFromJson(Map<String, dynamic> json) => _AppInfo(
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  category: $enumDecodeNullable(_$AppCategoryEnumMap, json['category']),
  language: $enumDecodeNullable(_$PhraseLanguageEnumMap, json['language']),
  brandColor: (json['brandColor'] as num?)?.toInt(),
);

Map<String, dynamic> _$AppInfoToJson(_AppInfo instance) => <String, dynamic>{
  'name': instance.name,
  'description': instance.description,
  'category': _$AppCategoryEnumMap[instance.category],
  'language': _$PhraseLanguageEnumMap[instance.language],
  'brandColor': instance.brandColor,
};

const _$AppCategoryEnumMap = {
  AppCategory.finance: 'finance',
  AppCategory.health: 'health',
  AppCategory.education: 'education',
  AppCategory.productivity: 'productivity',
  AppCategory.shopping: 'shopping',
  AppCategory.food: 'food',
  AppCategory.travel: 'travel',
  AppCategory.social: 'social',
  AppCategory.entertainment: 'entertainment',
  AppCategory.business: 'business',
  AppCategory.other: 'other',
};

const _$PhraseLanguageEnumMap = {
  PhraseLanguage.pt: 'pt',
  PhraseLanguage.en: 'en',
};

_ShotItem _$ShotItemFromJson(Map<String, dynamic> json) => _ShotItem(
  id: json['id'] as String,
  assetId: json['assetId'] as String,
  fileName: json['fileName'] as String,
  width: (json['width'] as num).toInt(),
  height: (json['height'] as num).toInt(),
  analysis: json['analysis'] == null
      ? null
      : ScreenAnalysis.fromJson(json['analysis'] as Map<String, dynamic>),
  document: _docFromJson(json['document'] as Map<String, dynamic>?),
  generated: _docFromJson(json['generated'] as Map<String, dynamic>?),
  phrases:
      (json['phrases'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  seed: (json['seed'] as num?)?.toInt() ?? 0,
  failed: json['failed'] as bool? ?? false,
);

Map<String, dynamic> _$ShotItemToJson(_ShotItem instance) => <String, dynamic>{
  'id': instance.id,
  'assetId': instance.assetId,
  'fileName': instance.fileName,
  'width': instance.width,
  'height': instance.height,
  'analysis': instance.analysis?.toJson(),
  'document': _docToJson(instance.document),
  'generated': _docToJson(instance.generated),
  'phrases': instance.phrases,
  'seed': instance.seed,
  'failed': instance.failed,
};

_Project _$ProjectFromJson(Map<String, dynamic> json) => _Project(
  id: json['id'] as String,
  app: AppInfo.fromJson(json['app'] as Map<String, dynamic>),
  format:
      $enumDecodeNullable(_$StoreFormatEnumMap, json['format']) ??
      StoreFormat.phonePortrait,
  mode:
      $enumDecodeNullable(_$ComposeModeEnumMap, json['mode']) ??
      ComposeMode.automatic,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => ShotItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ShotItem>[],
  styleSeed: (json['styleSeed'] as num?)?.toInt() ?? 0,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ProjectToJson(_Project instance) => <String, dynamic>{
  'id': instance.id,
  'app': instance.app.toJson(),
  'format': _$StoreFormatEnumMap[instance.format]!,
  'mode': _$ComposeModeEnumMap[instance.mode]!,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'styleSeed': instance.styleSeed,
  'updatedAt': instance.updatedAt.toIso8601String(),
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

const _$ComposeModeEnumMap = {
  ComposeMode.automatic: 'automatic',
  ComposeMode.manual: 'manual',
};
