import 'package:latlong2/latlong.dart';
import 'graph_structure.dart';
import 'priority_queue.dart';
import 'astar_node.dart';
import 'custom_map.dart';

class AStarPathfinder {
  final CustomMap<String, RouteNode> graph;
  final Distance _distance = const Distance();

  AStarPathfinder(this.graph);

  Route? findPath(
    RouteNode startNode,
    RouteNode endNode,
    LatLng originalStart,
    LatLng originalEnd,
  ) {
    final openSet = PriorityQueue<AStarNode>();
    final closedSet = <String>{};
    final gScore = CustomMap<String, double>();
    gScore[startNode.id] = 0;
    final fScore = CustomMap<String, double>();
    fScore[startNode.id] = _heuristic(startNode.location, endNode.location);
    final cameFrom = CustomMap<String, String>();

    openSet.add(AStarNode(nodeId: startNode.id, fScore: fScore[startNode.id]!));

    while (openSet.isNotEmpty) {
      final current = openSet.removeFirst();

      if (current.nodeId == endNode.id) {
        return _reconstructPath(
          cameFrom,
          current.nodeId,
          originalStart,
          originalEnd,
        );
      }

      closedSet.add(current.nodeId);

      final currentNode = graph[current.nodeId]!;
      for (var neighborId in currentNode.neighbors.keys) {
        if (closedSet.contains(neighborId)) continue;

        final tentativeGScore =
            gScore[current.nodeId]! + currentNode.neighbors[neighborId]!;

        if (!gScore.containsKey(neighborId) ||
            tentativeGScore < gScore[neighborId]!) {
          cameFrom[neighborId] = current.nodeId;
          gScore[neighborId] = tentativeGScore;

          final neighbor = graph[neighborId]!;
          fScore[neighborId] =
              tentativeGScore + _heuristic(neighbor.location, endNode.location);

          if (!openSet.any((n) => n.nodeId == neighborId)) {
            openSet.add(
              AStarNode(nodeId: neighborId, fScore: fScore[neighborId]!),
            );
          }
        }
      }
    }

    return null;
  }

  double _heuristic(LatLng a, LatLng b) {
    return _distance.as(LengthUnit.Meter, a, b);
  }

  Route _reconstructPath(
    CustomMap<String, String> cameFrom,
    String endId,
    LatLng originalStart,
    LatLng originalEnd,
  ) {
    var pathList = <LatLng>[originalEnd];
    String current = endId;
    double totalDistance = 0;

    pathList.add(graph[endId]!.location);

    while (cameFrom.containsKey(current)) {
      final previous = cameFrom[current]!;
      final currentNode = graph[current]!;
      final previousNode = graph[previous]!;

      pathList.add(previousNode.location);
      totalDistance += currentNode.neighbors[previous] ?? 0;
      current = previous;
    }

    pathList.add(originalStart);

    final path = pathList.reversed.toList();

    final estimatedMinutes = (totalDistance / 1000) / 5 * 60;

    return Route(
      path: path,
      distanceMeters: totalDistance,
      estimatedMinutes: estimatedMinutes,
    );
  }
}

