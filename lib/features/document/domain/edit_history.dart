/// Pilha de desfazer/refazer com limite de passos.
class EditHistory<T> {
  EditHistory(this._current, {this.limit = 100}) : assert(limit > 0);

  final int limit;
  T _current;
  final _undo = <T>[];
  final _redo = <T>[];

  T get current => _current;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  int get undoCount => _undo.length;

  /// Registra um novo estado e descarta o que podia ser refeito.
  void push(T next) {
    if (next == _current) return;
    _undo.add(_current);
    if (_undo.length > limit) _undo.removeAt(0);
    _redo.clear();
    _current = next;
  }

  T undo() {
    if (canUndo) {
      _redo.add(_current);
      _current = _undo.removeLast();
    }
    return _current;
  }

  T redo() {
    if (canRedo) {
      _undo.add(_current);
      _current = _redo.removeLast();
    }
    return _current;
  }
}
