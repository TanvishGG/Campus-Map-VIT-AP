import 'package:latlong2/latlong.dart';
import '../models/osm_data.dart';
import 'graph_structure.dart';
import 'custom_map.dart';

class NearestNodeSearch {
  final CustomMap<String, RouteNode> graph;
  final OSMParser osmParser;
  final Distance _distance = const Distance();

  NearestNodeSearch(this.graph, this.osmParser);

  List<RouteNode> findEntranceNodes(LatLng location) {
    final entranceNodes = <RouteNode>[];

    final buildingWay = _findBuildingAtLocation(location);
    if (buildingWay != null) {
      for (var nodeRef in buildingWay.nodeRefs) {
        if (graph.containsKey(nodeRef)) {
          final node = graph[nodeRef]!;
          if (node.neighbors.isNotEmpty) {
            entranceNodes.add(node);
          }
        }
      }

      if (entranceNodes.isNotEmpty) {
        return entranceNodes;
      }
    }

    final nearest = findNearestNode(location);
    if (nearest != null) {
      entranceNodes.add(nearest);
    }

    return entranceNodes;
  }

  RouteNode? findNearestNode(LatLng location) {
    RouteNode? nearest;
    double minDistance = double.infinity;
    const maxSearchRadius = 500.0;

    for (var node in graph.values) {
      final dist = _distance.as(LengthUnit.Meter, location, node.location);
      if (dist < minDistance && dist < maxSearchRadius) {
        minDistance = dist;
        nearest = node;
      }
    }

    return nearest;
  }

  OSMWay? _findBuildingAtLocation(LatLng location) {
    const double proximityThreshold = 50.0;

    for (var way in osmParser.ways.values) {
      if (!way.isBuilding || way.nodeRefs.isEmpty) continue;

      double sumLat = 0;
      double sumLon = 0;
      int count = 0;

      for (var nodeRef in way.nodeRefs) {
        final node = osmParser.getNode(nodeRef);
        if (node != null) {
          sumLat += node.lat;
          sumLon += node.lon;
          count++;
        }
      }

      if (count > 0) {
        final centerLat = sumLat / count;
        final centerLon = sumLon / count;
        final center = LatLng(centerLat, centerLon);
        final dist = _distance.as(LengthUnit.Meter, location, center);

        if (dist < proximityThreshold) {
          return way;
        }
      }
    }

    return null;
  }
}

