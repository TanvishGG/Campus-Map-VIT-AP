import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/osm_data.dart';
import '../services/campus_router.dart';
import '../widgets/loading_screen.dart';
import 'campus_map_screen.dart';
import 'places_list_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  OSMParser? _osmParser;
  CampusRouter? _router;
  Place? _selectedPlace;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _initializeOfflineData();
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

  void _onPlaceSelected(Place place) {
    setState(() {
      _selectedPlace = place;
      _currentIndex = 0;
    });
    _pageController.jumpToPage(0);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required String semanticLabel,
  }) {
    return Expanded(
      child: Semantics(
        label: semanticLabel,
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(
                            context,
                          ).colorScheme.primary.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: isSelected ? 26 : 22,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  style: TextStyle(
                    fontSize: isSelected ? 12 : 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                    letterSpacing: 0.3,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingScreen();
    }

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          CampusMapScreen(
            osmParser: _osmParser,
            router: _router,
            initialSelectedPlace: _selectedPlace,
            onPlaceSelected: (place) {
              setState(() => _selectedPlace = place);
            },
          ),
          PlacesListScreen(
            osmParser: _osmParser,
            onPlaceSelected: _onPlaceSelected,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
              spreadRadius: 0,
            ),
          ],
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context: context,
                  icon: Icons.map_rounded,
                  label: 'Map',
                  isSelected: _currentIndex == 0,
                  onTap: () {
                    setState(() => _currentIndex = 0);
                    _pageController.jumpToPage(0);
                  },
                  semanticLabel: 'Navigate to Map view',
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.list_rounded,
                  label: 'Places',
                  isSelected: _currentIndex == 1,
                  onTap: () {
                    setState(() => _currentIndex = 1);
                    _pageController.jumpToPage(1);
                  },
                  semanticLabel: 'Navigate to Places list view',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

