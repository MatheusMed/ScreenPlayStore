import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;

import '../../../app/providers.dart';
import '../../../core/ids.dart';
import '../../analysis/application/screen_analyzer.dart';
import '../../composer/domain/auto_composer.dart';
import '../../composer/domain/phrase_engine.dart';
import '../../document/domain/shot_document.dart';
import '../../document/domain/style_transfer.dart';
import '../../imaging/application/image_import.dart';
import '../../specs/domain/play_store_specs.dart';
import '../domain/project.dart';

enum ItemStage { waiting, decoding, reading, analyzing, composing, done, failed }

class RejectedFile {
  const RejectedFile(this.name, this.error);
  final String name;
  final ImportError error;
}

class ProjectState {
  const ProjectState({
    this.project,
    this.loading = false,
    this.running = false,
    this.importing = false,
    this.stages = const {},
    this.saveFailed = false,
  });

  final Project? project;
  final bool loading, running, importing;
  final Map<String, ItemStage> stages;
  final bool saveFailed;

  ProjectState copyWith({
    Project? project,
    bool? loading,
    bool? running,
    bool? importing,
    Map<String, ItemStage>? stages,
    bool? saveFailed,
  }) => ProjectState(
    project: project ?? this.project,
    loading: loading ?? this.loading,
    running: running ?? this.running,
    importing: importing ?? this.importing,
    stages: stages ?? this.stages,
    saveFailed: saveFailed ?? this.saveFailed,
  );
}

class _Cancelled implements Exception {
  const _Cancelled();
}

class ProjectController extends Notifier<ProjectState> {
  ProjectController(this.projectId);

  final String projectId;

  /// Imagens analisadas ao mesmo tempo.
  static const parallelism = 2;

  final _ready = Completer<void>();
  int _run = 0;
  Project? _unsaved;
  Future<void>? _saving;

  /// Mantém o projeto vivo até a gravação terminar, para uma reabertura
  /// imediata não ler dados antigos.
  KeepAliveLink? _alive;

  @override
  ProjectState build() {
    unawaited(_load());
    ref.onDispose(() => _run++);
    return const ProjectState(loading: true);
  }

  Future<void> get ready => _ready.future;

  /// Termina quando tudo o que foi alterado já está gravado.
  Future<void> get saved => _saving ?? Future.value();

  Future<void> _load() async {
    Project? p;
    try {
      p = await ref.read(projectRepositoryProvider).load(projectId);
    } on Object {
      p = null;
    }
    if (!ref.mounted) return;
    state = ProjectState(project: p);
    _ready.complete();
    if (p != null) {
      // Imagens trocadas no editor e não usadas saem na abertura seguinte.
      ref
          .read(projectRepositoryProvider)
          .pruneAssets(projectId, p.assetIds)
          .ignore();
    }
  }

  Project get _project => state.project!;

  void _set(Project p) {
    final next = p.copyWith(updatedAt: DateTime.now());
    state = state.copyWith(project: next);
    _unsaved = next;
    _alive ??= ref.keepAlive();
    _saving ??= _saveLoop(ref.read(projectRepositoryProvider).save);
  }

  // Alterações feitas durante uma gravação são agrupadas na próxima.
  Future<void> _saveLoop(Future<void> Function(Project) save) async {
    await Future<void>.delayed(Duration.zero);
    var failed = false;
    while (_unsaved != null) {
      final p = _unsaved!;
      _unsaved = null;
      try {
        await save(p);
        failed = false;
      } on Object {
        failed = true;
      }
    }
    _saving = null;
    if (ref.mounted && state.saveFailed != failed) {
      state = state.copyWith(saveFailed: failed);
    }
    _alive?.close();
    _alive = null;
  }

  // --- Dados e lista de imagens -------------------------------------------

  void updateApp(AppInfo app) => _set(_project.copyWith(app: app));

  /// Trocar o formato ou o modo descarta as imagens geradas.
  void configure(StoreFormat format, ComposeMode mode) {
    if (format == _project.format && mode == _project.mode) return;
    cancel();
    _set(
      _project.copyWith(
        format: format,
        mode: mode,
        items: [
          for (final i in _project.items)
            i.copyWith(document: null, generated: null, failed: false),
        ],
      ),
    );
  }

  Future<List<RejectedFile>> importFiles(List<IncomingFile> files) async {
    final repo = ref.read(projectRepositoryProvider);
    final rejected = <RejectedFile>[];
    state = state.copyWith(importing: true);
    for (final f in files) {
      try {
        final bytes = await f.read();
        final check = await checkIncoming(bytes);
        if (check.error case final error?) {
          rejected.add(RejectedFile(f.name, error));
          continue;
        }
        final assetId = newId();
        await repo.putAsset(projectId, assetId, bytes);
        if (!ref.mounted) return rejected;
        _set(
          _project.copyWith(
            items: [
              ..._project.items,
              ShotItem(
                id: newId(),
                assetId: assetId,
                fileName: f.name,
                width: check.width,
                height: check.height,
              ),
            ],
          ),
        );
      } on Object {
        rejected.add(RejectedFile(f.name, ImportError.corrupted));
      }
    }
    if (ref.mounted) state = state.copyWith(importing: false);
    return rejected;
  }

  /// Guarda uma imagem avulsa (fundo ou troca de print) para uso no editor.
  Future<(String, ImportCheck)> storeImage(Uint8List bytes) async {
    final check = await checkIncoming(bytes);
    if (check.error != null) return ('', check);
    final id = newId();
    await ref.read(projectRepositoryProvider).putAsset(projectId, id, bytes);
    return (id, check);
  }

  void reorder(int from, int to) => _set(_project.moveItem(from, to));

  void remove(String itemId) {
    final before = _project.assetIds;
    _set(
      _project.copyWith(
        items: _project.items.where((i) => i.id != itemId).toList(),
      ),
    );
    // Só o que este item usava; uma importação em andamento não é afetada.
    final unused = before.difference(_project.assetIds);
    final repo = ref.read(projectRepositoryProvider);
    saved.then((_) => repo.deleteAssets(unused)).ignore();
  }

  // --- Processamento -------------------------------------------------------

  void _stage(String id, ItemStage s) =>
      state = state.copyWith(stages: {...state.stages, id: s});

  void cancel() {
    if (!state.running) return;
    _run++;
    state = state.copyWith(running: false, stages: const {});
  }

  /// Processa o que ainda não tem documento. A análise é paralela; a
  /// composição segue a ordem da loja, para o resultado ser determinístico.
  Future<void> process({bool retryFailed = false}) async {
    if (state.running) return;
    final run = ++_run;
    bool stale() => run != _run || !ref.mounted;
    void check() {
      if (stale()) throw const _Cancelled();
    }

    final todo = [
      for (final i in _project.items)
        if (i.document == null && (retryFailed || !i.failed)) i.id,
    ];
    state = state.copyWith(
      running: true,
      stages: {for (final id in todo) id: ItemStage.waiting},
    );

    final analyses = {for (final id in todo) id: Completer<void>()};
    var next = 0;
    Future<void> worker() async {
      while (next < todo.length && !stale()) {
        final id = todo[next++];
        try {
          await _analyze(id, check);
        } on _Cancelled {
          // Libera quem espera; o laço de composição percebe o cancelamento.
        } on Object {
          if (!stale()) {
            final i = _project.item(id);
            if (i != null) _set(_project.replaceItem(i.copyWith(failed: true)));
            _stage(id, ItemStage.failed);
          }
        }
        // No cancelamento, o outro trabalhador pode já ter liberado este.
        if (!analyses[id]!.isCompleted) analyses[id]!.complete();
      }
      for (final c in analyses.values) {
        if (stale() && !c.isCompleted) c.complete();
      }
    }

    final workers = [for (var i = 0; i < parallelism; i++) worker()];
    for (final id in todo) {
      await analyses[id]!.future;
      if (stale()) break;
      final item = _project.item(id);
      if (item == null || item.failed) continue;
      _stage(id, ItemStage.composing);
      try {
        await _compose(id);
        if (stale()) break;
        _stage(id, ItemStage.done);
      } on Object {
        if (stale()) break;
        final i = _project.item(id);
        if (i != null) _set(_project.replaceItem(i.copyWith(failed: true)));
        _stage(id, ItemStage.failed);
      }
    }
    await Future.wait(workers);
    if (!stale()) state = state.copyWith(running: false);
  }

  Future<void> _analyze(String id, void Function() check) async {
    check();
    final item = _project.item(id);
    if (item == null) return;
    if (item.analysis != null && item.analysis!.ocrAvailable) {
      _set(_project.replaceItem(item.copyWith(failed: false)));
      return;
    }
    final bytes = await ref.read(projectRepositoryProvider).asset(item.assetId);
    check();
    if (bytes == null) throw StateError('Imagem ausente.');
    final analysis = await ref.read(screenAnalyzerProvider).analyze(
      bytes,
      width: item.width,
      height: item.height,
      checkCancelled: check,
      onStage: (s) {
        check();
        _stage(id, switch (s) {
          AnalysisStage.decoding => ItemStage.decoding,
          AnalysisStage.reading => ItemStage.reading,
          AnalysisStage.analyzing => ItemStage.analyzing,
        });
      },
    );
    check();
    final current = _project.item(id);
    if (current == null) return;
    _set(
      _project.replaceItem(current.copyWith(analysis: analysis, failed: false)),
    );
  }

  Future<List<String>> _phrases(ShotItem item) async {
    final p = _project;
    final used = {
      for (final i in p.items)
        if (i.id != item.id) ...{
          ...i.phrases,
          ...?i.document?.texts.map((t) => t.text),
        },
    };
    final a = item.analysis!;
    final local = const PhraseEngine().suggest(
      PhraseRequest(
        app: p.app,
        type: a.type,
        texts: a.texts,
        seed: item.seed + p.styleSeed * 17,
        // Uma nova versão também não repete as frases anteriores.
        used: {...used, ...item.phrases},
      ),
    );
    final cloud = ref.read(copywriterProvider);
    if (cloud == null) return local;
    try {
      final bytes = await ref
          .read(projectRepositoryProvider)
          .asset(item.assetId);
      final reduced = await ref
          .read(previewImagesProvider)
          .reducedPng(bytes!, 768);
      final remote = await cloud.suggest(
        png: reduced,
        app: p.app,
        type: a.type,
        used: used,
      );
      final good = remote.where(PhraseEngine.isAcceptable).toList();
      return {...good, ...local}.take(3).toList();
    } on Object {
      // Sem rede ou sem crédito: as frases locais continuam valendo.
      return local;
    }
  }

  ComposeSource _source(ShotItem i, [List<String>? phrases]) => ComposeSource(
    id: i.id,
    assetId: i.assetId,
    width: i.width,
    height: i.height,
    analysis: i.analysis!,
    phrases: phrases ?? i.phrases,
  );

  Future<void> _compose(String id) async {
    final phrases = await _phrases(_project.item(id)!);
    if (!ref.mounted) return;
    final p = _project;
    final index = p.items.indexWhere((i) => i.id == id);
    if (index < 0) return;
    final item = p.items[index];
    final measurer = ref.read(textMeasurerProvider);
    final source = _source(item, phrases);

    final ShotDocument doc;
    if (p.mode == ComposeMode.manual) {
      doc = neutralDocument(
        source: source,
        format: p.format,
        title: p.app.name,
        measurer: measurer,
      );
    } else {
      final composer = AutoComposer(measurer);
      final reference = p.items.firstWhere((i) => i.analysis != null).analysis!;
      final style = composer.styleFor(
        reference: reference,
        seed: p.styleSeed,
        brandColor: p.app.brandColor,
      );
      final others = p.items.where((i) => i.id != id && i.analysis != null);
      doc = composer.compose(
        source: source,
        style: style,
        template: composer.templateFor(
          index,
          p.items.length,
          p.styleSeed,
          item.seed,
        ),
        format: p.format,
        index: index,
        count: p.items.length,
        seed: item.seed + p.styleSeed * 13,
        companion: others.isEmpty ? null : _source(others.first),
      );
    }
    _set(
      p.replaceItem(
        item.copyWith(
          document: doc,
          generated: doc,
          phrases: phrases,
          failed: false,
        ),
      ),
    );
  }

  /// Nova versão de uma imagem. A confirmação de perda é feita na tela.
  Future<void> regenerate(String itemId) async {
    final item = _project.item(itemId);
    if (item?.analysis == null) return process(retryFailed: true);
    _set(_project.replaceItem(item!.copyWith(seed: item.seed + 1)));
    await _compose(itemId);
  }

  /// Nova versão de todas, com outro estilo. Com [keepEdited], as imagens
  /// editadas à mão ficam como estão.
  Future<void> regenerateAll({bool keepEdited = false}) async {
    _set(_project.copyWith(styleSeed: _project.styleSeed + 1));
    for (final i in [..._project.items]) {
      if (i.analysis == null || (keepEdited && i.edited)) continue;
      await _compose(i.id);
      if (!ref.mounted) return;
    }
  }

  // --- Edição --------------------------------------------------------------

  void saveDocument(String itemId, ShotDocument doc) {
    final item = _project.item(itemId);
    if (item == null || item.document == doc) return;
    _set(_project.replaceItem(item.copyWith(document: doc)));
  }

  void applyStyleToAll(String fromItemId, ShotDocument from) => _set(
    _project.copyWith(
      items: [
        for (final i in _project.items)
          if (i.id == fromItemId)
            i.copyWith(document: from)
          else if (i.document case final d?)
            i.copyWith(document: applyStyle(from, d))
          else
            i,
      ],
    ),
  );
}

