import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_play_store/features/projects/domain/project.dart';
import 'package:screen_play_store/features/projects/infrastructure/app_database.dart';

import '../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late DriftProjectRepository repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftProjectRepository(db);
  });
  tearDown(() => db.close());

  Project make(String id, int day) => Project(
    id: id,
    app: AppInfo(name: 'App $id'),
    updatedAt: DateTime(2026, 1, day),
    items: [
      ShotItem(
        id: 'i',
        assetId: 'a$id',
        fileName: 'x.png',
        width: 1080,
        height: 1920,
        document: sampleDoc(),
      ),
    ],
  );

  test('salva, lista do mais recente ao mais antigo e reabre igual', () async {
    await repo.save(make('1', 1));
    await repo.save(make('2', 2));
    final list = await repo.watchAll().first;
    expect(list.map((p) => p.id), ['2', '1']);
    expect(list.first.count, 1);
    expect(await repo.load('1'), make('1', 1));
    expect(await repo.load('x'), isNull);
  });

  test('a lista avisa quando algo muda', () async {
    final counts = repo.watchAll().map((l) => l.length);
    final done = expectLater(counts, emitsInOrder([0, 1, 0]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await repo.save(make('1', 1));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await repo.delete('1');
    await done;
  });

  test('imagens: gravar, limpar e apagar junto com o projeto', () async {
    await repo.save(make('1', 1));
    for (final id in ['a', 'b', 'c']) {
      await repo.putAsset('1', id, Uint8List.fromList([1, 2, 3]));
    }
    await repo.deleteAssets({'a'});
    expect(await repo.asset('a'), isNull);
    await repo.pruneAssets('1', {'b'});
    expect(await repo.asset('b'), [1, 2, 3]);
    expect(await repo.asset('c'), isNull);
    await repo.delete('1');
    expect(await repo.asset('b'), isNull);
  });

  test('configurações gravam por chave', () async {
    final s = DriftSettingsStore(db);
    await s.write('language', 'pt');
    await s.write('language', 'en');
    expect(await s.readAll(), {'language': 'en'});
  });
}
