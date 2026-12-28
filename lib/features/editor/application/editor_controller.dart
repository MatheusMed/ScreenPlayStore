import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/ids.dart';
import '../../document/domain/edit_history.dart';
import '../../document/domain/shot_document.dart';
import '../../document/domain/text_measurer.dart';
import '../../specs/domain/store_validator.dart';
import '../domain/layer_edit.dart';

/// Deslocamento em andamento. Move só a composição das camadas; o documento
/// muda uma única vez, ao soltar.
class DragState {
  const DragState(this.layerId, this.snap);
  final String layerId;
  final SnapResult snap;
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// Estado de uma sessão de edição. Cada camada tem o próprio aviso de
/// redesenho, então mexer em uma não repinta as outras.
class EditorController {
  EditorController(
    ShotDocument initial, {
    required this.measurer,
    required this.review,
  }) : _saved = initial,
       _history = EditHistory(initial),
       live = ValueNotifier(initial),
       structure = ValueNotifier(_ids(initial)),
       issues = ValueNotifier(review(initial));

  static const backgroundId = 'background';

  final TextMeasurer measurer;
  final List<StoreIssue> Function(ShotDocument doc) review;
  final EditHistory<ShotDocument> _history;
  ShotDocument _saved;

  /// Documento mostrado, incluindo a alteração em andamento.
  final ValueNotifier<ShotDocument> live;

  /// Ordem das camadas; muda só quando a pilha muda.
  final ValueNotifier<List<String>> structure;
  final ValueNotifier<String?> selected = ValueNotifier(null);
  final ValueNotifier<DragState?> drag = ValueNotifier(null);
  final ValueNotifier<List<StoreIssue>> issues;

  /// Muda a cada passo confirmado, para os botões de desfazer e salvar.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// Há algo diferente do salvo, inclusive um texto ainda em digitação.
  final ValueNotifier<bool> dirty = ValueNotifier(false);

  final _signals = <String, _Signal>{};
  Timer? _reviewTimer;
  bool _disposed = false;

  static List<String> _ids(ShotDocument d) => [for (final l in d.layers) l.id];

  ShotDocument get document => live.value;
  bool get canUndo => _history.canUndo;
  bool get canRedo => _history.canRedo;
  LayerEditor get edit => LayerEditor(live.value, measurer);

  ShotLayer? get selectedLayer {
    final id = selected.value;
    return id == null ? null : document.layer(id);
  }

  Listenable signal(String id) => _signals.putIfAbsent(id, _Signal.new);

  void repaintAll() {
    for (final s in _signals.values) {
      s.fire();
    }
  }

  void _show(ShotDocument next) {
    final old = live.value;
    if (identical(old, next)) return;
    live.value = next;
    dirty.value = next != _saved;
    final ids = _ids(next);
    if (!listEquals(ids, structure.value)) structure.value = ids;
    final sel = selected.value;
    if (sel != null && sel != backgroundId && !ids.contains(sel)) {
      selected.value = null;
    }

    final changed = <String>{};
    if (old.background != next.background) changed.add(backgroundId);
    final before = {for (final l in old.layers) l.id: l};
    final after = {for (final l in next.layers) l.id: l};
    for (final id in {...before.keys, ...after.keys}) {
      final a = before[id], b = after[id];
      if (identical(a, b) || a == b) continue;
      changed.add(id);
      // O desfoque é desenhado dentro do print.
      for (final l in [a, b]) {
        if (l is BlurLayer) changed.add(l.targetId);
      }
    }
    for (final l in next.layers) {
      if (l is HighlightLayer && changed.contains(l.targetId)) changed.add(l.id);
    }
    for (final id in changed) {
      _signals[id]?.fire();
    }
  }

  void _scheduleReview() {
    _reviewTimer ??= Timer(const Duration(milliseconds: 150), () {
      _reviewTimer = null;
      if (!_disposed) issues.value = review(live.value);
    });
  }

  /// Mostra uma alteração contínua sem criar passo no histórico.
  void preview(ShotDocument next) {
    _show(next);
    _scheduleReview();
  }

  /// Confirma o que está na tela como um único passo.
  void commit() {
    if (live.value == _history.current) return;
    _history.push(live.value);
    _confirmed();
  }

  void apply(ShotDocument next) {
    _show(next);
    commit();
  }

  void _confirmed() {
    _reviewTimer?.cancel();
    _reviewTimer = null;
    issues.value = review(live.value);
    revision.value++;
  }

  void undo() {
    cancelDrag();
    _show(_history.undo());
    _confirmed();
  }

  void redo() {
    cancelDrag();
    _show(_history.redo());
    _confirmed();
  }

  void markSaved() {
    _saved = _history.current;
    dirty.value = live.value != _saved;
    revision.value++;
  }

  // --- Camadas -------------------------------------------------------------

  void previewLayer(ShotLayer l) => preview(document.replaceLayer(l));
  void applyLayer(ShotLayer l) => apply(document.replaceLayer(l));

  void add(ShotLayer layer) {
    apply(document.addLayer(layer));
    selected.value = layer.id;
  }

  void deleteSelected() {
    final l = selectedLayer;
    if (l == null || l.locked) return;
    apply(document.removeLayer(l.id));
  }

  void duplicateSelected() {
    final l = selectedLayer;
    if (l == null) return;
    final id = newId();
    final copy = switch (l) {
      final ScreenshotLayer s => s.copyWith(id: id, locked: false),
      final TextLayer t => t.copyWith(id: id, locked: false),
      final HighlightLayer h => h.copyWith(id: id, locked: false),
      final ShapeLayer s => s.copyWith(id: id, locked: false),
      final BlurLayer b => b.copyWith(id: id, locked: false),
    };
    final off = document.format.width * 0.03;
    add(edit.moved(copy, off, off));
  }

  void toggleLock(ShotLayer l) => applyLayer(l.copyWith(locked: !l.locked));
  void toggleVisible(ShotLayer l) =>
      applyLayer(l.copyWith(visible: !l.visible));

  /// Passo pelas setas do teclado, em pixels da imagem.
  void nudge(double dx, double dy) {
    final l = selectedLayer;
    if (l == null || l.locked) return;
    applyLayer(edit.moved(l, dx, dy));
  }

  // --- Arraste -------------------------------------------------------------

  /// Camadas que acompanham a que está sendo arrastada.
  bool follows(String id, String draggedId) {
    if (id == draggedId) return true;
    final l = document.layer(id);
    return l is HighlightLayer && l.targetId == draggedId;
  }

  void dragBy(String id, double dx, double dy, double tolerance) {
    final l = document.layer(id);
    if (l == null || l.locked) return;
    drag.value = DragState(id, edit.snap(l, dx, dy, tolerance));
  }

  void endDrag() {
    final d = drag.value;
    if (d == null) return;
    final l = document.layer(d.layerId);
    // O documento muda antes de zerar o deslocamento, no mesmo quadro.
    if (l != null) applyLayer(edit.moved(l, d.snap.dx, d.snap.dy));
    drag.value = null;
  }

  void cancelDrag() => drag.value = null;

  void dispose() {
    _disposed = true;
    _reviewTimer?.cancel();
    for (final n in [
      live,
      structure,
      selected,
      drag,
      issues,
      revision,
      dirty,
    ]) {
      n.dispose();
    }
    for (final s in _signals.values) {
      s.dispose();
    }
  }
}
