import 'package:flutter/material.dart' hide Route;
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/osm_data.dart';
import '../services/campus_router.dart';
import '../services/graph_structure.dart' as routing;
import '../widgets/loading_screen.dart';
import '../widgets/map_search_bar.dart';
import '../widgets/search_results_list.dart';
import '../widgets/place_selection_card.dart';
import '../widgets/active_navigation_bar.dart';
import '../widgets/map_controls.dart';

class CampusMapScreen extends StatefulWidget {
  final OSMParser? osmParser;
  final CampusRouter? router;
  final Place? initialSelectedPlace;
  final Function(Place)? onPlaceSelected;

  const CampusMapScreen({
    super.key,
    this.osmParser,
    this.router,
    this.initialSelectedPlace,
    this.onPlaceSelected,
  });

  @override
  State<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isLoading = true;
  bool _isTrackingLocation = false;
  bool _showSearchResults = false;
  bool _isNavigating = false;

  Position? _currentPosition;
  double? _gpsAccuracy;
  OSMParser? _osmParser;
  CampusRouter? _router;
  routing.Route? _currentRoute;
  Place? _selectedDestination;
  List<Place> _searchResults = [];

  static const LatLng campusCenter = LatLng(16.49422500, 80.49851000);
  static final LatLngBounds campusBounds = LatLngBounds(
    const LatLng(16.4908400, 80.4943800),
    const LatLng(16.4976100, 80.5026400),
  );

  @override
  void initState() {
    super.initState();

    if (widget.osmParser != null && widget.router != null) {
      _osmParser = widget.osmParser;
      _router = widget.router;
      _selectedDestination = widget.initialSelectedPlace;
      setState(() => _isLoading = false);

      if (_selectedDestination != null) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _mapController.move(_selectedDestination!.location, 18.0);
        });
      }
    } else {
      _initializeOfflineData();
    }

    _startLocationTracking();
  }

  Future<void> _initializeOfflineData() async {
    setState(() => _isLoading = true);

    try {
      final osmXml = await rootBundle.loadString('assets/map.osm');

      _osmParser = OSMParser();
      await _osmParser!.parseOSMData(osmXml);

      try {
        final officesJson = await rootBundle.loadString('assets/offices.json');
        await _osmParser!.loadOffices(officesJson);
      } catch (e) {
        print('⚠️ Offices not found or error loading: $e');
      }

      try {
        final generalPlacesJson = await rootBundle.loadString(
          'assets/general_places.json',
        );
        await _osmParser!.loadGeneralPlaces(generalPlacesJson);
      } catch (e) {
        print('⚠️ General places not found or error loading: $e');
      }

      _router = CampusRouter(_osmParser!);
      _router!.buildRoutingGraph();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading map data: $e')));
      }
    }
  }

  Future<void> _startLocationTracking() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
        );
        if (mounted) {
          setState(() {
            _currentPosition = position;
            _gpsAccuracy = position.accuracy;
          });
        }

        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 3,
          ),
        ).listen((Position position) {
          if (mounted) {
            setState(() {
              _currentPosition = position;
              _gpsAccuracy = position.accuracy;
            });

            if (_isTrackingLocation) {
              _mapController.move(
                LatLng(position.latitude, position.longitude),
                _mapController.camera.zoom,
              );
            }

            if (_isNavigating &&
                _selectedDestination != null &&
                _router != null) {
              _recalculateRoute();
            }
          }
        });
      }
    } catch (e) {}
  }

  void _onSearchChanged(String query) {
    if (_osmParser == null || query.isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    setState(() {
      _searchResults = _osmParser!.searchPlaces(query);
      _showSearchResults = _searchResults.isNotEmpty;
    });
  }

  void _selectPlace(Place place) {
    setState(() {
      _selectedDestination = place;
      _showSearchResults = false;
      _searchController.text = place.name;
      _isNavigating = false;
      _currentRoute = null;
    });

    _searchFocusNode.unfocus();
    _mapController.move(place.location, 18.0);

    widget.onPlaceSelected?.call(place);
  }

  void _startNavigation() {
    if (_currentPosition == null ||
        _selectedDestination == null ||
        _router == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Location or destination not available',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    final start = LatLng(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );
    final end = _selectedDestination!.location;

    final route = _router!.findRoute(start, end);

    if (route != null) {
      setState(() {
        _currentRoute = route;
        _isNavigating = true;
        _isTrackingLocation = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Navigation started',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade700,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.wrong_location_outlined, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Could not find a route',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _recalculateRoute() {
    if (_currentPosition == null ||
        _selectedDestination == null ||
        _router == null ||
        !_isNavigating) {
      return;
    }

    final start = LatLng(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );
    final end = _selectedDestination!.location;

    final route = _router!.findRoute(start, end);

    if (route != null) {
      setState(() {
        _currentRoute = route;
      });
    }
  }

  void _stopNavigation() {
    setState(() {
      _currentRoute = null;
      _selectedDestination = null;
      _isNavigating = false;
      _searchController.clear();
    });
  }

  void _centerOnLocation() {
    if (_currentPosition != null) {
      _mapController.move(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        18.0,
      );
      setState(() => _isTrackingLocation = true);
    }
  }

  void _centerOnCampus() {
    _mapController.move(campusCenter, 17.0);
    setState(() => _isTrackingLocation = false);
  }

  void _zoomIn() {
    final zoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, zoom + 1);
  }

  void _zoomOut() {
    final zoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, zoom - 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingScreen();
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: campusCenter,
              initialZoom: 17.5,
              minZoom: 17.0,
              maxZoom: 19.0,
              cameraConstraint: CameraConstraint.containCenter(
                bounds: campusBounds,
              ),
              onPositionChanged: (position, hasGesture) {
                if (hasGesture) {
                  final center = position.center;
                  if (!campusBounds.contains(center)) {
                    final clampedLat = center.latitude.clamp(
                      campusBounds.southWest.latitude,
                      campusBounds.northEast.latitude,
                    );
                    final clampedLon = center.longitude.clamp(
                      campusBounds.southWest.longitude,
                      campusBounds.northEast.longitude,
                    );
                    _mapController.move(
                      LatLng(clampedLat, clampedLon),
                      position.zoom,
                    );
                  }
                }
              },
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vitap.campus_map',
                maxZoom: 19,
                tileSize: 256,
                panBuffer: 2,
                keepBuffer: 5,
                retinaMode: false,
              ),

              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [
                      campusBounds.southWest,
                      LatLng(
                        campusBounds.northEast.latitude,
                        campusBounds.southWest.longitude,
                      ),
                      campusBounds.northEast,
                      LatLng(
                        campusBounds.southWest.latitude,
                        campusBounds.northEast.longitude,
                      ),
                      campusBounds.southWest,
                    ],
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.3),
                    strokeWidth: 2,
                  ),
                ],
              ),

              if (_currentRoute != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _currentRoute!.path,
                      color: Theme.of(context).colorScheme.primary,
                      strokeWidth: 8,
                      borderColor: Colors.white,
                      borderStrokeWidth: 3,
                      gradientColors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primary.withOpacity(0.8),
                      ],
                    ),
                  ],
                ),

              MarkerLayer(
                markers: [
                  if (_currentPosition != null)
                    Marker(
                      width: 60,
                      height: 60,
                      point: LatLng(
                        _currentPosition!.latitude,
                        _currentPosition!.longitude,
                      ),
                      child: Semantics(
                        label: 'Your current location',
                        child: _AnimatedLocationMarker(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),

                  if (_selectedDestination != null)
                    Marker(
                      width: 60,
                      height: 60,
                      point: _selectedDestination!.location,
                      child: Semantics(
                        label: 'Destination: ${_selectedDestination!.name}',
                        child: _AnimatedDestinationMarker(),
                      ),
                    ),
                ],
              ),
            ],
          ),

          MapSearchBar(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: _onSearchChanged,
            onClear: () {
              _searchController.clear();
              _stopNavigation();
              _onSearchChanged('');
            },
          ),

          if (_showSearchResults)
            SearchResultsList(
              results: _searchResults,
              onPlaceSelected: _selectPlace,
            ),

          if (_selectedDestination != null && !_isNavigating)
            PlaceSelectionCard(
              destination: _selectedDestination!,
              onStartNavigation: _startNavigation,
              onClose: _stopNavigation,
            ),

          if (_isNavigating && _currentRoute != null)
            ActiveNavigationBar(
              destination: _selectedDestination!,
              route: _currentRoute!,
              onClose: _stopNavigation,
              gpsAccuracy: _gpsAccuracy,
            ),

          MapControls(
            isTrackingLocation: _isTrackingLocation,
            onCampusCenter: _centerOnCampus,
            onMyLocation: _centerOnLocation,
            onZoomIn: _zoomIn,
            onZoomOut: _zoomOut,
            gpsAccuracy: _gpsAccuracy,
            isNavigating: _isNavigating,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }
}

class _AnimatedLocationMarker extends StatefulWidget {
  final Color color;

  const _AnimatedLocationMarker({required this.color});

  @override
  State<_AnimatedLocationMarker> createState() =>
      _AnimatedLocationMarkerState();
}

class _AnimatedLocationMarkerState extends State<_AnimatedLocationMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 60 * _animation.value,
              height: 60 * _animation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withOpacity(0.3 * (1 - _animation.value)),
              ),
            ),

            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withOpacity(0.15),
              ),
            ),

            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnimatedDestinationMarker extends StatefulWidget {
  const _AnimatedDestinationMarker();

  @override
  State<_AnimatedDestinationMarker> createState() =>
      _AnimatedDestinationMarkerState();
}

class _AnimatedDestinationMarkerState extends State<_AnimatedDestinationMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _bounceAnimation = Tween<double>(begin: 0, end: -5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _bounceAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Icon(
              Icons.location_on_rounded,
              size: 60,
              color: Colors.red.shade600,
              shadows: const [Shadow(color: Colors.black26, blurRadius: 6)],
            ),
          ),
        );
      },
    );
  }
}

