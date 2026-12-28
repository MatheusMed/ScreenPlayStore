import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:screen_play_store/app/providers.dart';
import 'package:screen_play_store/core/geometry.dart';
import 'package:screen_play_store/features/analysis/domain/ocr_engine.dart';
import 'package:screen_play_store/features/analysis/domain/screen_analysis.dart';
import 'package:screen_play_store/features/export/application/export_service.dart';
import 'package:screen_play_store/features/export/domain/file_gateway.dart';
import 'package:screen_play_store/features/imaging/application/image_import.dart';
import 'package:screen_play_store/features/imaging/domain/image_core.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/projects/domain/project_repository.dart';
import 'package:screen_play_store/features/settings/domain/settings_store.dart';

import 'fixtures.dart';

class MemoryRepository implements ProjectRepository {
  final projects = <String, Project>{};
  final assets = <String, Uint8List>{};
  final _changes = StreamController<void>.broadcast();
  bool failSaves = false;
  int saves = 0;

  @override
  Stream<List<ProjectSummary>> watchAll() async* {
    List<ProjectSummary> all() => [
      for (final p in projects.values)
        ProjectSummary(
          id: p.id,
          name: p.app.name,
          updatedAt: p.updatedAt,
          count: p.items.length,
        ),
    ];
    yield all();
    yield* _changes.stream.map((_) => all());
  }

  @override
  Future<Project?> load(String id) async => projects[id];

  @override
  Future<void> save(Project p) async {
    if (failSaves) throw StateError('disco cheio');
    saves++;
    projects[p.id] = p;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    projects.remove(id);
    _changes.add(null);
  }

  @override
  Future<void> putAsset(String projectId, String id, Uint8List bytes) async =>
      assets[id] = bytes;

  @override
  Future<Uint8List?> asset(String id) async => assets[id];

  @override
  Future<void> deleteAssets(Set<String> ids) async =>
      ids.forEach(assets.remove);

  @override
  Future<void> pruneAssets(String projectId, Set<String> keep) async =>
      assets.removeWhere((k, _) => !keep.contains(k));
}

class FakeOcr implements OcrEngine {
  FakeOcr({this.fail = false, this.gate});
  bool fail;

  /// Quando presente, a leitura espera a liberação.
  Completer<void>? gate;
  int reads = 0;

  @override
  Future<List<OcrText>> read(RgbaImage image) async {
    reads++;
    await gate?.future;
    if (fail) throw const OcrUnavailable('teste');
    return const [
      OcrText(
        rect: NRect(0.1, 0.08, 0.5, 0.03),
        text: 'Saldo da conta',
        confidence: 0.98,
      ),
    ];
  }

  @override
  Future<void> dispose() async {}
}

class FakeGateway implements FileGateway {
  List<IncomingFile> next = const [];
  Object? failWith;
  bool accept = true;
  final delivered = <ExportedFile>[];
  String? zipName;

  @override
  Future<List<IncomingFile>> pickImages({bool multiple = true}) async => next;

  @override
  List<DeliveryKind> get deliveries => const [
    DeliveryKind.folder,
    DeliveryKind.zip,
  ];

  @override
  Future<bool> deliver(
    DeliveryKind kind,
    List<ExportedFile> files,
    String zipName,
  ) async {
    if (failWith case final e?) throw DeliveryFailed(e);
    if (!accept) return false;
    delivered.addAll(files);
    this.zipName = zipName;
    return true;
  }
}

class MemorySettings implements SettingsStore {
  MemorySettings([Map<String, String>? values]) : values = {...?values};
  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async => {...values};

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

class MemorySecret implements SecretStore {
  MemorySecret([this.value]);
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String? v) async => value = v;
}

class TestApp {
  final repo = MemoryRepository();
  final ocr = FakeOcr();
  final gateway = FakeGateway();
  final settings = MemorySettings();
  final secret = MemorySecret();

  List<Override> get overrides => [
    projectRepositoryProvider.overrideWithValue(repo),
    ocrEngineProvider.overrideWithValue(ocr),
    fileGatewayProvider.overrideWithValue(gateway),
    settingsStoreProvider.overrideWithValue(settings),
    secretStoreProvider.overrideWithValue(secret),
  ];

  ProviderContainer container([List<Override> extra = const []]) =>
      ProviderContainer(overrides: [...overrides, ...extra]);

  Project seedProject({
    String id = 'p',
    String name = 'Meu Bolso',
    ComposeMode mode = ComposeMode.automatic,
  }) {
    final p = Project(
      id: id,
      app: AppInfo(name: name, category: AppCategory.finance),
      mode: mode,
      updatedAt: DateTime(2026),
    );
    repo.projects[id] = p;
    return p;
  }
}

/// Prints sintéticos, um de cada cor.
Future<List<IncomingFile>> samplePrints(int n, {int w = 540, int h = 960}) async {
  const colors = [
    0xff2457c5, 0xff0f8a5f, 0xffc2410c, 0xff7c3aed, //
    0xffbe185d, 0xff0e7490, 0xff4d7c0f, 0xff334155,
  ];
  return [
    for (var i = 0; i < n; i++)
      await () async {
        final bytes = await pngBytes(
          solidImage(w, h, 0xffffffff, [
            (const NRect(0, 0, 1, 0.14), colors[i % colors.length]),
            (const NRect(0.08, 0.3, 0.84, 0.22), colors[(i + 1) % 8]),
            (const NRect(0.08, 0.6, 0.84, 0.05), 0xffd0d4dc),
          ]),
        );
        return IncomingFile('print_${i + 1}.png', () async => bytes);
      }(),
  ];
}
