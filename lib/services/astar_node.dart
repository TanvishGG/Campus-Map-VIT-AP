class AStarNode implements Comparable<AStarNode> {
  final String nodeId;
  final double fScore;

  AStarNode({required this.nodeId, required this.fScore});

  @override
  int compareTo(AStarNode other) {
    return fScore.compareTo(other.fScore);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AStarNode &&
          runtimeType == other.runtimeType &&
          nodeId == other.nodeId;

  @override
  int get hashCode => nodeId.hashCode;
}

