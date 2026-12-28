import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../projects/domain/project.dart';
import '../../specs/domain/store_validator.dart';
import '../domain/export_naming.dart';
import '../domain/file_gateway.dart';
import 'export_service.dart';

enum EntryStatus { waiting, working, done, failed }

class ExportEntry {
  const ExportEntry(
    this.itemId,
    this.index, {
    this.status = EntryStatus.waiting,
    this.file,
    this.issues = const [],
    this.jpegWouldHelp = false,
  });

  final String itemId;
  final int index;
  final EntryStatus status;
  final ExportedFile? file;

  /// Por que falhou; vazia em falhas inesperadas.
  final List<StoreIssue> issues;
  final bool jpegWouldHelp;
}

class ExportState {
  const ExportState({
    this.entries = const [],
    this.blocking = const [],
    this.running = false,
  });

  final List<ExportEntry> entries;

  /// Erros do conjunto que impedem a exportação.
  final List<StoreIssue> blocking;
  final bool running;

  List<ExportedFile> get files => [for (final e in entries) ?e.file];
  bool get complete =>
      entries.isNotEmpty && entries.every((e) => e.status == EntryStatus.done);
}

class ExportController extends Notifier<ExportState> {
  ExportController(this.projectId);
  final String projectId;

  int _run = 0;

  @override
  ExportState build() {
    ref.onDispose(() => _run++);
    return const ExportState();
  }

  Project get _project => ref.read(projectProvider(projectId)).project!;

  void _replace(ExportEntry e) => state = ExportState(
    entries: [for (final x in state.entries) x.itemId == e.itemId ? e : x],
    blocking: state.blocking,
    running: state.running,
  );

  /// Gera todas, uma por vez. A falha de uma não interrompe as outras.
  Future<void> start() async {
    final p = _project;
    final run = ++_run;
    final blocking = validateCount(
      p.items.length,
      p.format,
    ).where((i) => i.isError).toList();
    state = ExportState(
      entries: [
        for (final (n, i) in p.items.indexed) ExportEntry(i.id, n),
      ],
      blocking: blocking,
      running: blocking.isEmpty,
    );
    if (blocking.isNotEmpty) return;
    for (final e in [...state.entries]) {
      await _export(e, false, run);
      if (run != _run) return;
    }
    state = ExportState(entries: state.entries);
  }

  /// Repete só uma imagem, opcionalmente em JPEG.
  Future<void> retry(String itemId, {bool jpeg = false}) => _export(
    state.entries.firstWhere((e) => e.itemId == itemId),
    jpeg,
    _run,
  );

  Future<void> _export(ExportEntry e, bool jpeg, int run) async {
    final p = _project;
    final doc = p.item(e.itemId)?.document;
    _replace(ExportEntry(e.itemId, e.index, status: EntryStatus.working));
    ExportEntry result;
    try {
      if (doc == null) {
        throw const ExportRejected([StoreIssue.error(IssueCode.noScreenshot)]);
      }
      final errors = validateDocument(
        doc,
        ref.read(textMeasurerProvider),
      ).where((i) => i.isError).toList();
      if (errors.isNotEmpty) throw ExportRejected(errors);
      final bytes = await ref
          .read(exportServiceProvider)
          .encode(doc, jpeg: jpeg);
      result = ExportEntry(
        e.itemId,
        e.index,
        status: EntryStatus.done,
        file: ExportedFile(
          exportFileName(p.app.name, p.format, e.index, jpeg ? 'jpg' : 'png'),
          bytes,
        ),
      );
    } on ExportRejected catch (x) {
      result = ExportEntry(
        e.itemId,
        e.index,
        status: EntryStatus.failed,
        issues: x.issues,
        jpegWouldHelp: x.jpegWouldHelp,
      );
    } on Object {
      result = ExportEntry(e.itemId, e.index, status: EntryStatus.failed);
    }
    if (run == _run && ref.mounted) _replace(result);
  }

  Future<bool> deliver(DeliveryKind kind) => ref
      .read(fileGatewayProvider)
      .deliver(
        kind,
        state.files,
        exportZipName(_project.app.name, _project.format),
      );
}
