class PriorityQueue<T extends Comparable<T>> {
  final List<T> _heap = [];

  bool get isNotEmpty => _heap.isNotEmpty;
  bool get isEmpty => _heap.isEmpty;
  int get length => _heap.length;

  void add(T item) {
    _heap.add(item);
    _heap.sort((a, b) => a.compareTo(b));
  }

  T removeFirst() => _heap.removeAt(0);

  bool any(bool Function(T) test) => _heap.any(test);

  void clear() => _heap.clear();
}

