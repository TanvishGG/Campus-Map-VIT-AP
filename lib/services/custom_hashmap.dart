class CustomHashMap<K, V> {
  static const int _initialCapacity = 16;
  static const double _loadFactorThreshold = 0.75;

  late List<List<_Entry<K, V>>?> _buckets;
  int _size = 0;
  int _capacity;

  CustomHashMap({int capacity = _initialCapacity}) : _capacity = capacity {
    _buckets = List<List<_Entry<K, V>>?>.filled(capacity, null);
  }

  int get length => _size;

  bool get isEmpty => _size == 0;

  bool get isNotEmpty => _size > 0;

  Iterable<K> get keys {
    final result = <K>[];
    for (var bucket in _buckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          result.add(entry.key);
        }
      }
    }
    return result;
  }

  Iterable<V> get values {
    final result = <V>[];
    for (var bucket in _buckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          result.add(entry.value);
        }
      }
    }
    return result;
  }

  Iterable<MapEntry<K, V>> get entries {
    final result = <MapEntry<K, V>>[];
    for (var bucket in _buckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          result.add(MapEntry(entry.key, entry.value));
        }
      }
    }
    return result;
  }

  int _getBucketIndex(K key) {
    final hash = key.hashCode;
    return hash.abs() % _capacity;
  }

  void operator []=(K key, V value) {
    final index = _getBucketIndex(key);

    _buckets[index] ??= <_Entry<K, V>>[];

    final bucket = _buckets[index]!;

    for (var i = 0; i < bucket.length; i++) {
      if (bucket[i].key == key) {
        bucket[i] = _Entry(key, value);
        return;
      }
    }

    bucket.add(_Entry(key, value));
    _size++;

    if (_size / _capacity > _loadFactorThreshold) {
      _resize();
    }
  }

  V? operator [](K key) {
    final index = _getBucketIndex(key);
    final bucket = _buckets[index];

    if (bucket == null) return null;

    for (var entry in bucket) {
      if (entry.key == key) {
        return entry.value;
      }
    }

    return null;
  }

  bool containsKey(K key) {
    final index = _getBucketIndex(key);
    final bucket = _buckets[index];

    if (bucket == null) return false;

    for (var entry in bucket) {
      if (entry.key == key) {
        return true;
      }
    }

    return false;
  }

  bool containsValue(V value) {
    for (var bucket in _buckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          if (entry.value == value) {
            return true;
          }
        }
      }
    }
    return false;
  }

  V? remove(K key) {
    final index = _getBucketIndex(key);
    final bucket = _buckets[index];

    if (bucket == null) return null;

    for (var i = 0; i < bucket.length; i++) {
      if (bucket[i].key == key) {
        final value = bucket[i].value;
        bucket.removeAt(i);
        _size--;
        return value;
      }
    }

    return null;
  }

  void clear() {
    _buckets = List<List<_Entry<K, V>>?>.filled(_capacity, null);
    _size = 0;
  }

  void addAll(CustomHashMap<K, V> other) {
    for (var entry in other.entries) {
      this[entry.key] = entry.value;
    }
  }

  void _resize() {
    final oldBuckets = _buckets;
    _capacity *= 2;
    _buckets = List<List<_Entry<K, V>>?>.filled(_capacity, null);
    _size = 0;

    for (var bucket in oldBuckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          this[entry.key] = entry.value;
        }
      }
    }
  }

  void forEach(void Function(K key, V value) action) {
    for (var bucket in _buckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          action(entry.key, entry.value);
        }
      }
    }
  }

  @override
  String toString() {
    final buffer = StringBuffer('{');
    var first = true;
    for (var bucket in _buckets) {
      if (bucket != null) {
        for (var entry in bucket) {
          if (!first) buffer.write(', ');
          buffer.write('${entry.key}: ${entry.value}');
          first = false;
        }
      }
    }
    buffer.write('}');
    return buffer.toString();
  }
}

class _Entry<K, V> {
  final K key;
  final V value;

  _Entry(this.key, this.value);
}

