import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/project.dart';
import '../../settings/domain/settings_store.dart';
import '../domain/project_repository.dart';

part 'app_database.g.dart';

@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get itemCount => integer()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get json => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AssetRow')
class StoredAssets extends Table {
  TextColumn get id => text()();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  BlobColumn get bytes => blob()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Projects, StoredAssets, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(
    // Nome antigo do app. Mudar aqui esconderia os projetos já salvos.
    name: 'vitrineshot',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

class DriftProjectRepository implements ProjectRepository {
  DriftProjectRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<ProjectSummary>> watchAll() {
    // Só as colunas do resumo: o JSON completo não é lido para listar.
    final t = _db.projects;
    final q = _db.selectOnly(t)
      ..addColumns([t.id, t.name, t.itemCount, t.updatedAt])
      ..orderBy([OrderingTerm.desc(t.updatedAt)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          ProjectSummary(
            id: r.read(t.id)!,
            name: r.read(t.name)!,
            count: r.read(t.itemCount)!,
            updatedAt: r.read(t.updatedAt)!,
          ),
      ],
    );
  }

  @override
  Future<Project?> load(String id) async {
    final row = await (_db.select(
      _db.projects,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return Project.fromJson(jsonDecode(row.json) as Map<String, dynamic>);
  }

  @override
  Future<void> save(Project p) => _db
      .into(_db.projects)
      .insertOnConflictUpdate(
        ProjectsCompanion.insert(
          id: p.id,
          name: p.app.name,
          itemCount: p.items.length,
          updatedAt: p.updatedAt,
          json: jsonEncode(p.toJson()),
        ),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.projects)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> putAsset(String projectId, String assetId, Uint8List bytes) =>
      _db
          .into(_db.storedAssets)
          .insertOnConflictUpdate(
            StoredAssetsCompanion.insert(
              id: assetId,
              projectId: projectId,
              bytes: bytes,
            ),
          );

  @override
  Future<Uint8List?> asset(String assetId) async {
    final row = await (_db.select(
      _db.storedAssets,
    )..where((t) => t.id.equals(assetId))).getSingleOrNull();
    return row?.bytes;
  }

  @override
  Future<void> deleteAssets(Set<String> ids) =>
      (_db.delete(_db.storedAssets)..where((t) => t.id.isIn(ids))).go();

  @override
  Future<void> pruneAssets(String projectId, Set<String> keep) =>
      (_db.delete(_db.storedAssets)..where(
            (t) => t.projectId.equals(projectId) & t.id.isNotIn(keep),
          ))
          .go();
}

class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this._db);
  final AppDatabase _db;

  @override
  Future<Map<String, String>> readAll() async => {
    for (final r in await _db.select(_db.settings).get()) r.key: r.value,
  };

  @override
  Future<void> write(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: value),
      );
}
