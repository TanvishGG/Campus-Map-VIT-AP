import 'package:latlong2/latlong.dart';
import '../models/osm_data.dart';
import 'graph_structure.dart';
import 'custom_map.dart';

class GraphBuilder {
  final OSMParser osmParser;
  final CustomMap<String, RouteNode> routeGraph =
      CustomMap<String, RouteNode>();
  final Distance _distance = const Distance();

  GraphBuilder(this.osmParser);

  void buildGraph() {
    final highways = osmParser.getHighways();

    for (var way in highways) {
      if (way.highwayType == 'construction') {
        continue;
      }

      final List<OSMNode?> wayNodes = way.nodeRefs
          .map((ref) => osmParser.getNode(ref))
          .toList();

      for (int i = 0; i < wayNodes.length - 1; i++) {
        final node1 = wayNodes[i];
        final node2 = wayNodes[i + 1];

        if (node1 == null || node2 == null) {
          continue;
        }

        final dist = _distance.as(LengthUnit.Meter, node1.latLng, node2.latLng);

        _addEdge(node1, node2, dist);
        _addEdge(node2, node1, dist);
      }
    }
  }

  void _addEdge(OSMNode from, OSMNode to, double distance) {
    if (!routeGraph.containsKey(from.id)) {
      routeGraph[from.id] = RouteNode(id: from.id, location: from.latLng);
    }
    routeGraph[from.id]!.neighbors[to.id] = distance;
  }

  CustomMap<String, RouteNode> getGraph() => routeGraph;
}

