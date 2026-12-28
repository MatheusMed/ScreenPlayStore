/// Cache LRU limitado por custo (por exemplo, bytes).
class LruCache<K, V> {
  LruCache({required this.maxCost, required this.costOf, this.onEvict});

  final int maxCost;
  final int Function(V value) costOf;

  /// Chamado uma vez para cada valor que sai do cache.
  final void Function(V value)? onEvict;

  final _map = <K, V>{};
  int _cost = 0;

  int get length => _map.length;
  int get cost => _cost;
  Iterable<K> get keys => _map.keys;

  V? get(K key) {
    final v = _map.remove(key);
    if (v != null) _map[key] = v;
    return v;
  }

  void put(K key, V value) {
    remove(key);
    _map[key] = value;
    _cost += costOf(value);
    // O item recém-inserido permanece mesmo que sozinho passe do limite.
    while (_cost > maxCost && _map.length > 1) {
      remove(_map.keys.first);
    }
  }

  void remove(K key) {
    final v = _map.remove(key);
    if (v == null) return;
    _cost -= costOf(v);
    onEvict?.call(v);
  }

  void removeWhere(bool Function(K key) test) =>
      _map.keys.where(test).toList().forEach(remove);

  void clear() => _map.keys.toList().forEach(remove);
}
