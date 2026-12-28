import 'package:freezed_annotation/freezed_annotation.dart';

import '../../analysis/domain/screen_analysis.dart';
import '../../document/domain/document_migration.dart';
import '../../document/domain/shot_document.dart';
import '../../specs/domain/play_store_specs.dart';

part 'project.freezed.dart';
part 'project.g.dart';

enum ComposeMode { automatic, manual }

enum PhraseLanguage { pt, en }

enum AppCategory {
  finance,
  health,
  education,
  productivity,
  shopping,
  food,
  travel,
  social,
  entertainment,
  business,
  other,
}

@freezed
abstract class AppInfo with _$AppInfo {
  const factory AppInfo({
    required String name,
    @Default('') String description,
    AppCategory? category,
    PhraseLanguage? language,
    int? brandColor,
  }) = _AppInfo;

  factory AppInfo.fromJson(Map<String, dynamic> json) =>
      _$AppInfoFromJson(json);
}

Map<String, dynamic>? _docToJson(ShotDocument? d) => d?.toJson();
ShotDocument? _docFromJson(Map<String, dynamic>? j) =>
    j == null ? null : documentFromStoredJson(j);

@freezed
abstract class ShotItem with _$ShotItem {
  const ShotItem._();

  const factory ShotItem({
    required String id,
    required String assetId,
    required String fileName,
    required int width,
    required int height,
    ScreenAnalysis? analysis,

    /// Documento atual, com as edições do usuário.
    @JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? document,

    /// Última versão gerada pelo app, usada para restaurar e comparar.
    @JsonKey(fromJson: _docFromJson, toJson: _docToJson)
    ShotDocument? generated,
    @Default(<String>[]) List<String> phrases,
    @Default(0) int seed,

    /// O processamento falhou por completo nesta imagem.
    @Default(false) bool failed,
  }) = _ShotItem;

  factory ShotItem.fromJson(Map<String, dynamic> json) =>
      _$ShotItemFromJson(json);

  bool get edited => document != null && document != generated;
}

@freezed
abstract class Project with _$Project {
  const Project._();

  const factory Project({
    required String id,
    required AppInfo app,
    @Default(StoreFormat.phonePortrait) StoreFormat format,
    @Default(ComposeMode.automatic) ComposeMode mode,
    @Default(<ShotItem>[]) List<ShotItem> items,

    /// Semente do estilo comum a todas as imagens.
    @Default(0) int styleSeed,
    required DateTime updatedAt,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  ShotItem? item(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  Project replaceItem(ShotItem item) => copyWith(
    items: [for (final i in items) i.id == item.id ? item : i],
  );

  /// Troca uma posição da lista, como no arrastar para reordenar.
  Project moveItem(int from, int to) {
    final list = [...items];
    list.insert(to.clamp(0, list.length - 1), list.removeAt(from));
    return copyWith(items: list);
  }

  Set<String> get assetIds => {
    for (final i in items) ...{
      i.assetId,
      ...?i.document?.assetIds,
      ...?i.generated?.assetIds,
    },
  };

  /// Todas as imagens já têm um documento ou falharam.
  bool get processed =>
      items.isNotEmpty && items.every((i) => i.document != null || i.failed);
}
