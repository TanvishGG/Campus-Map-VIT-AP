import 'package:latlong2/latlong.dart';
import '../models/osm_data.dart';
import 'graph_structure.dart';
import 'graph_builder.dart';
import 'astar_algorithm.dart';
import 'nearest_node_search.dart';
import 'custom_map.dart';

class CampusRouter {
  final OSMParser osmParser;
  late final GraphBuilder _graphBuilder;
  late final AStarPathfinder _pathfinder;
  late final NearestNodeSearch _nodeSearch;

  CustomMap<String, RouteNode> get routeGraph => _graphBuilder.routeGraph;

  CampusRouter(this.osmParser) {
    _graphBuilder = GraphBuilder(osmParser);
  }

  void buildRoutingGraph() {
    _graphBuilder.buildGraph();
    _pathfinder = AStarPathfinder(_graphBuilder.getGraph());
    _nodeSearch = NearestNodeSearch(_graphBuilder.getGraph(), osmParser);
  }

  Route? findRoute(LatLng start, LatLng end) {
    final startNodes = _nodeSearch.findEntranceNodes(start);
    final endNodes = _nodeSearch.findEntranceNodes(end);

    if (startNodes.isEmpty || endNodes.isEmpty) {
      return null;
    }

    Route? bestRoute;
    double shortestDistance = double.infinity;

    for (var startNode in startNodes) {
      for (var endNode in endNodes) {
        final route = _pathfinder.findPath(startNode, endNode, start, end);

        if (route != null && route.distanceMeters < shortestDistance) {
          shortestDistance = route.distanceMeters;
          bestRoute = route;
        }
      }
    }

    return bestRoute;
  }
}

