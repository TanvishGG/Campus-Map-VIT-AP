import 'package:latlong2/latlong.dart';
import 'custom_map.dart';

class RouteNode {
  final String id;
  final LatLng location;
  final CustomMap<String, double> neighbors;

  RouteNode({
    required this.id,
    required this.location,
    CustomMap<String, double>? neighbors,
  }) : neighbors = neighbors ?? CustomMap<String, double>();
}

class Route {
  final List<LatLng> path;
  final double distanceMeters;
  final double estimatedMinutes;

  Route({
    required this.path,
    required this.distanceMeters,
    required this.estimatedMinutes,
  });

  String get distanceText {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    } else {
      return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
    }
  }

  String get timeText {
    if (estimatedMinutes < 1) {
      return '< 1 min';
    } else {
      return '${estimatedMinutes.round()} min';
    }
  }
}

