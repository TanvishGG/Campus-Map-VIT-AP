import 'package:flutter/material.dart';
import '../models/osm_data.dart';

class PlacesListScreen extends StatefulWidget {
  final OSMParser? osmParser;
  final Function(Place) onPlaceSelected;

  const PlacesListScreen({
    super.key,
    required this.osmParser,
    required this.onPlaceSelected,
  });

  @override
  State<PlacesListScreen> createState() => _PlacesListScreenState();
}

class _PlacesListScreenState extends State<PlacesListScreen>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();
  List<Place> _filteredPlaces = [];
  List<Place> _allPlaces = [];
  String _selectedCategory = 'All';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  void _loadPlaces() {
    if (widget.osmParser != null) {
      setState(() {
        _allPlaces = widget.osmParser!.getAllPlaces();
        _filteredPlaces = List.from(_allPlaces);
      });
    }
  }

  void _filterPlaces(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredPlaces = _allPlaces
            .where(
              (p) => _selectedCategory == 'All' || _matchesCategory(p.type),
            )
            .toList();
      } else {
        _filteredPlaces = _allPlaces
            .where(
              (p) =>
                  p.name.toLowerCase().contains(query.toLowerCase()) &&
                  (_selectedCategory == 'All' || _matchesCategory(p.type)),
            )
            .toList();
      }
    });
  }

  bool _matchesCategory(String type) {
    final lowerType = type.toLowerCase();
    switch (_selectedCategory) {
      case 'Buildings':
        return lowerType == 'building' ||
            lowerType == 'university' ||
            lowerType == 'college';
      case 'Hostels':
        return lowerType == 'hostel' ||
            lowerType == 'motel' ||
            lowerType == 'guest_house';
      case 'Facilities':
        return lowerType == 'sports_centre' ||
            lowerType == 'stadium' ||
            lowerType == 'pitch' ||
            lowerType == 'food_court' ||
            lowerType == 'restaurant' ||
            lowerType == 'cafe' ||
            lowerType == 'library' ||
            lowerType == 'parking';
      case 'Offices':
        return lowerType.contains('office') ||
            lowerType.contains('laboratory') ||
            lowerType == 'room';
      case 'General':
        return lowerType == 'gate' ||
            lowerType == 'atm' ||
            lowerType == 'healthcare' ||
            lowerType == 'post office' ||
            lowerType == 'shop';
      default:
        return true;
    }
  }

  String _formatPlaceType(String type) {
    switch (type.toLowerCase()) {
      case 'university':
        return 'University Building';
      case 'building':
        return 'Academic Building';
      case 'hostel':
        return 'Hostel';
      case 'motel':
        return 'Guest House';
      case 'guest_house':
        return 'Guest House';
      case 'sports_centre':
        return 'Sports Center';
      case 'pitch':
        return 'Sports Field';
      case 'food_court':
        return 'Food Court';
      case 'restaurant':
        return 'Restaurant';
      case 'cafe':
        return 'Cafe';
      case 'library':
        return 'Library';
      case 'parking':
        return 'Parking';
      case 'gate':
        return 'Gate';
      case 'atm':
        return 'ATM';
      case 'healthcare':
        return 'Healthcare';
      case 'post office':
        return 'Post Office';
      case 'shop':
        return 'Shop';
      default:
        return type
            .split('_')
            .map(
              (word) =>
                  word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
            )
            .join(' ');
    }
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _filterPlaces(_searchController.text);
    });
  }

  IconData _getPlaceIcon(String type) {
    switch (type.toLowerCase()) {
      case 'university':
      case 'college':
        return Icons.school;
      case 'building':
        return Icons.business;

      case 'hostel':
        return Icons.hotel;
      case 'motel':
      case 'guest_house':
        return Icons.hotel_outlined;

      case 'library':
        return Icons.local_library;

      case 'food_court':
      case 'restaurant':
        return Icons.restaurant;
      case 'cafe':
        return Icons.local_cafe;
      case 'fast_food':
        return Icons.fastfood;

      case 'sports_centre':
      case 'stadium':
        return Icons.sports_soccer;
      case 'pitch':
        return Icons.sports_basketball;
      case 'playground':
        return Icons.park;

      case 'parking':
        return Icons.local_parking;
      case 'bus_station':
        return Icons.directions_bus;

      case 'gate':
        return Icons.exit_to_app;
      case 'atm':
        return Icons.atm;
      case 'healthcare':
        return Icons.local_hospital;
      case 'post office':
        return Icons.mail;
      case 'shop':
        return Icons.shopping_bag;

      default:
        return Icons.place;
    }
  }

  Color _getCategoryColor(String type) {
    switch (type.toLowerCase()) {
      case 'university':
      case 'college':
      case 'building':
        return Colors.blue;

      case 'hostel':
      case 'motel':
      case 'guest_house':
        return Colors.purple;

      case 'library':
        return Colors.orange;

      case 'food_court':
      case 'restaurant':
      case 'cafe':
      case 'fast_food':
        return Colors.green;

      case 'sports_centre':
      case 'stadium':
      case 'pitch':
      case 'playground':
        return Colors.teal;

      case 'parking':
      case 'bus_station':
        return Colors.grey;

      case 'gate':
        return Colors.brown;
      case 'atm':
        return Colors.green;
      case 'healthcare':
        return Colors.red;
      case 'post office':
        return Colors.indigo;
      case 'shop':
        return Colors.amber;

      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (widget.osmParser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_city,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Campus Places',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                              Text(
                                '${_filteredPlaces.length} locations',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search places...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _filterPlaces('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: _filterPlaces,
                    ),
                  ),

                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        _CategoryChip(
                          label: 'All',
                          icon: Icons.apps,
                          isSelected: _selectedCategory == 'All',
                          onTap: () => _filterByCategory('All'),
                        ),
                        _CategoryChip(
                          label: 'Buildings',
                          icon: Icons.business,
                          isSelected: _selectedCategory == 'Buildings',
                          onTap: () => _filterByCategory('Buildings'),
                        ),
                        _CategoryChip(
                          label: 'Offices',
                          icon: Icons.meeting_room,
                          isSelected: _selectedCategory == 'Offices',
                          onTap: () => _filterByCategory('Offices'),
                        ),
                        _CategoryChip(
                          label: 'Hostels',
                          icon: Icons.hotel,
                          isSelected: _selectedCategory == 'Hostels',
                          onTap: () => _filterByCategory('Hostels'),
                        ),
                        _CategoryChip(
                          label: 'Facilities',
                          icon: Icons.local_library,
                          isSelected: _selectedCategory == 'Facilities',
                          onTap: () => _filterByCategory('Facilities'),
                        ),
                        _CategoryChip(
                          label: 'General',
                          icon: Icons.location_city,
                          isSelected: _selectedCategory == 'General',
                          onTap: () => _filterByCategory('General'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          Expanded(
            child: _filteredPlaces.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 80,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No places found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search or category',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: _filteredPlaces.length,
                    itemBuilder: (context, index) {
                      final place = _filteredPlaces[index];
                      return _PlaceCard(
                        place: place,
                        icon: _getPlaceIcon(place.type),
                        color: _getCategoryColor(place.type),
                        formattedType: _formatPlaceType(place.type),
                        onTap: () => widget.onPlaceSelected(place),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: Theme.of(context).colorScheme.primaryContainer,
        checkmarkColor: Theme.of(context).colorScheme.primary,
        backgroundColor: Colors.grey.shade100,
        labelStyle: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final Place place;
  final IconData icon;
  final Color color;
  final String formattedType;
  final VoidCallback onTap;

  const _PlaceCard({
    required this.place,
    required this.icon,
    required this.color,
    required this.formattedType,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.category,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            formattedType,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          place.roomNumber != null
                              ? Icons.room
                              : Icons.location_on,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            place.roomNumber != null
                                ? '${place.roomNumber}${place.building != null ? " - ${place.building}" : ""}'
                                : '${place.location.latitude.toStringAsFixed(4)}, ${place.location.longitude.toStringAsFixed(4)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                              fontFamily: place.roomNumber != null
                                  ? null
                                  : 'monospace',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.navigation,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

