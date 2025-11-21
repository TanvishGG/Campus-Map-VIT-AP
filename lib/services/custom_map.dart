import 'custom_hashmap.dart';

class CustomMap<K, V> {
  final CustomHashMap<K, V> _internal;

  CustomMap() : _internal = CustomHashMap<K, V>();

  CustomMap.from(CustomMap<K, V> other) : _internal = CustomHashMap<K, V>() {
    _internal.addAll(other._internal);
  }

  int get length => _internal.length;

  bool get isEmpty => _internal.isEmpty;

  bool get isNotEmpty => _internal.isNotEmpty;

  Iterable<K> get keys => _internal.keys;

  Iterable<V> get values => _internal.values;

  Iterable<MapEntry<K, V>> get entries => _internal.entries;

  void operator []=(K key, V value) {
    _internal[key] = value;
  }

  V? operator [](K key) {
    return _internal[key];
  }

  bool containsKey(K key) {
    return _internal.containsKey(key);
  }

  bool containsValue(V value) {
    return _internal.containsValue(value);
  }

  V? remove(K key) {
    return _internal.remove(key);
  }

  void clear() {
    _internal.clear();
  }

  void addAll(CustomMap<K, V> other) {
    _internal.addAll(other._internal);
  }

  void forEach(void Function(K key, V value) action) {
    _internal.forEach(action);
  }

  V putIfAbsent(K key, V Function() ifAbsent) {
    if (!containsKey(key)) {
      final value = ifAbsent();
      this[key] = value;
      return value;
    }
    return this[key]!;
  }

  V? update(K key, V Function(V value) update, {V Function()? ifAbsent}) {
    if (containsKey(key)) {
      final existingValue = this[key];
      if (existingValue != null) {
        final newValue = update(existingValue);
        this[key] = newValue;
        return newValue;
      }
    }
    if (ifAbsent != null) {
      final value = ifAbsent();
      this[key] = value;
      return value;
    }
    return null;
  }

  @override
  String toString() {
    return _internal.toString();
  }
}

