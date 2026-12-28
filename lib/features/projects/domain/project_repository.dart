import 'dart:typed_data';

import 'project.dart';

class ProjectSummary {
  const ProjectSummary({
    required this.id,
    required this.name,
    required this.updatedAt,
    required this.count,
  });

  final String id, name;
  final DateTime updatedAt;
  final int count;
}

abstract interface class ProjectRepository {
  Stream<List<ProjectSummary>> watchAll();
  Future<Project?> load(String id);
  Future<void> save(Project project);
  Future<void> delete(String id);

  Future<void> putAsset(String projectId, String assetId, Uint8List bytes);
  Future<Uint8List?> asset(String assetId);

  Future<void> deleteAssets(Set<String> ids);

  /// Apaga as imagens do projeto que não estão em [keep].
  Future<void> pruneAssets(String projectId, Set<String> keep);
}
