import 'package:xml/xml.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import '../services/custom_map.dart';

class OSMNode {
  final String id;
  final double lat;
  final double lon;
  final CustomMap<String, String> tags;

  OSMNode({
    required this.id,
    required this.lat,
    required this.lon,
    CustomMap<String, String>? tags,
  }) : tags = tags ?? CustomMap<String, String>();

  LatLng get latLng => LatLng(lat, lon);
}

class OSMWay {
  final String id;
  final List<String> nodeRefs;
  final CustomMap<String, String> tags;

  OSMWay({required this.id, required this.nodeRefs, required this.tags});

  bool get isHighway => tags.containsKey('highway');
  bool get isBuilding => tags.containsKey('building');
  bool get isAmenity => tags.containsKey('amenity');

  String? get name => tags['name'];
  String? get highwayType => tags['highway'];
  String? get buildingType => tags['building'];
  String? get amenityType => tags['amenity'];
}

class Place {
  final String id;
  final String name;
  final LatLng location;
  final String type;
  final CustomMap<String, String> tags;
  final String? roomNumber;
  final String? building;
  final bool isOffice;

  Place({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.tags,
    this.roomNumber,
    this.building,
    this.isOffice = false,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final tagsMap = CustomMap<String, String>();
    final jsonTags = json['tags'] as Map? ?? {};
    for (var entry in jsonTags.entries) {
      tagsMap[entry.key.toString()] = entry.value.toString();
    }

    return Place(
      id: json['id'] as String,
      name: json['name'] as String,
      location: LatLng(
        (json['latitude'] as num).toDouble(),
        (json['longitude'] as num).toDouble(),
      ),
      type: type,
      tags: tagsMap,
      roomNumber: json['room_number'] as String?,
      building: json['tags']?['building'] as String?,
      isOffice: type.toLowerCase() == 'office',
    );
  }

  String get displayName {
    if (roomNumber != null && roomNumber!.isNotEmpty) {
      return '$name ($roomNumber)';
    }
    return name;
  }
}

class OSMParser {
  final CustomMap<String, OSMNode> nodes = CustomMap<String, OSMNode>();
  final CustomMap<String, OSMWay> ways = CustomMap<String, OSMWay>();
  final List<Place> places = [];

  Future<void> parseOSMData(String osmXml) async {
    final document = XmlDocument.parse(osmXml);
    final osmElement = document.findElements('osm').first;

    for (var nodeElement in osmElement.findElements('node')) {
      final id = nodeElement.getAttribute('id')!;
      final lat = double.parse(nodeElement.getAttribute('lat')!);
      final lon = double.parse(nodeElement.getAttribute('lon')!);

      final tags = CustomMap<String, String>();
      for (var tag in nodeElement.findElements('tag')) {
        tags[tag.getAttribute('k')!] = tag.getAttribute('v')!;
      }

      nodes[id] = OSMNode(id: id, lat: lat, lon: lon, tags: tags);
    }

    for (var wayElement in osmElement.findElements('way')) {
      final id = wayElement.getAttribute('id')!;

      final nodeRefs = <String>[];
      for (var nd in wayElement.findElements('nd')) {
        nodeRefs.add(nd.getAttribute('ref')!);
      }

      final tags = CustomMap<String, String>();
      for (var tag in wayElement.findElements('tag')) {
        tags[tag.getAttribute('k')!] = tag.getAttribute('v')!;
      }

      final way = OSMWay(id: id, nodeRefs: nodeRefs, tags: tags);
      ways[id] = way;

      if (way.name != null && nodeRefs.isNotEmpty) {
        final centerNode = _getCenterOfWay(nodeRefs);
        if (centerNode != null) {
          String placeType = 'unknown';

          if (tags.containsKey('tourism')) {
            placeType = tags['tourism']!;
          } else if (tags.containsKey('amenity')) {
            placeType = tags['amenity']!;
          } else if (tags.containsKey('leisure')) {
            placeType = tags['leisure']!;
          } else if (tags.containsKey('building')) {
            final buildingValue = tags['building']!;
            placeType = (buildingValue == 'yes' || buildingValue == 'unknown')
                ? 'building'
                : buildingValue;
          }

          places.add(
            Place(
              id: id,
              name: way.name!,
              location: centerNode,
              type: placeType,
              tags: tags,
            ),
          );
        }
      }
    }

    print('✅ Parsed ${nodes.length} nodes');
    print('✅ Parsed ${ways.length} ways');
    print('✅ Loaded ${places.length} buildings and amenities');
  }

  Future<void> loadOffices(String jsonContent) async {
    try {
      final Map<String, dynamic> data = json.decode(jsonContent);
      final List<dynamic> officesList = data['offices'] as List<dynamic>;

      int officeCount = 0;
      for (var placeJson in officesList) {
        final office = Place.fromJson(placeJson as Map<String, dynamic>);
        places.add(office);
        officeCount++;
      }

      print('✅ Loaded $officeCount offices from JSON');
    } catch (e) {
      print('❌ Error loading offices: $e');
    }
  }

  Future<void> loadGeneralPlaces(String jsonContent) async {
    try {
      final Map<String, dynamic> data = json.decode(jsonContent);
      final List<dynamic> generalPlacesList = data['places'] as List<dynamic>;

      int generalCount = 0;
      for (var placeJson in generalPlacesList) {
        final generalPlace = Place.fromJson(placeJson as Map<String, dynamic>);
        places.add(generalPlace);
        generalCount++;
      }

      print('✅ Loaded $generalCount general point places from JSON');
    } catch (e) {
      print('❌ Error loading general places: $e');
    }
  }

  LatLng? _getCenterOfWay(List<String> nodeRefs) {
    if (nodeRefs.isEmpty) return null;

    double sumLat = 0;
    double sumLon = 0;
    int count = 0;

    for (var ref in nodeRefs) {
      final node = nodes[ref];
      if (node != null) {
        sumLat += node.lat;
        sumLon += node.lon;
        count++;
      }
    }

    if (count == 0) return null;
    return LatLng(sumLat / count, sumLon / count);
  }

  List<OSMWay> getHighways() {
    return ways.values.where((way) => way.isHighway).toList();
  }

  List<OSMWay> getBuildings() {
    return ways.values.where((way) => way.isBuilding).toList();
  }

  List<Place> searchPlaces(String query) {
    if (query.isEmpty) return [];

    final lowerQuery = query.toLowerCase();
    return places
        .where((place) => place.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  List<Place> getAllPlaces() {
    return List.from(places);
  }

  OSMNode? getNode(String id) => nodes[id];

  OSMWay? getWay(String id) => ways[id];
}

