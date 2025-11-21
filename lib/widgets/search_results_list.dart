import 'package:flutter/material.dart';
import '../models/osm_data.dart';

class SearchResultsList extends StatefulWidget {
  final List<Place> results;
  final ValueChanged<Place> onPlaceSelected;

  const SearchResultsList({
    super.key,
    required this.results,
    required this.onPlaceSelected,
  });

  @override
  State<SearchResultsList> createState() => _SearchResultsListState();
}

class _SearchResultsListState extends State<SearchResultsList>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 88,
      left: 16,
      right: 16,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Semantics(
            label: '${widget.results.length} search results found',
            child: Material(
              elevation: 12,
              borderRadius: BorderRadius.circular(20),
              shadowColor: Colors.black.withOpacity(0.3),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 400),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${widget.results.length} ${widget.results.length == 1 ? 'Result' : 'Results'}',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: widget.results.length,
                        separatorBuilder: (context, index) =>
                            Divider(height: 1, indent: 72),
                        itemBuilder: (context, index) {
                          final place = widget.results[index];
                          return Semantics(
                            label:
                                '${place.name}, ${place.type}. Tap to select',
                            button: true,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              leading: Hero(
                                tag: 'place_icon_${place.id}',
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getPlaceIcon(place.type),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    size: 24,
                                  ),
                                ),
                              ),
                              title: Text(
                                place.displayName,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Row(
                                children: [
                                  Icon(
                                    Icons.category_rounded,
                                    size: 14,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      place.type,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withOpacity(0.7),
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 16,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.3),
                              ),
                              onTap: () => widget.onPlaceSelected(place),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getPlaceIcon(String type) {
    final lowerType = type.toLowerCase();

    if (lowerType.contains('office')) return Icons.business_center_rounded;
    if (lowerType.contains('laboratory') || lowerType.contains('lab')) {
      return Icons.science_rounded;
    }
    if (lowerType == 'room') return Icons.meeting_room_rounded;

    if (lowerType == 'university') return Icons.school_rounded;
    if (lowerType.contains('building')) return Icons.business_rounded;
    if (lowerType.contains('library')) return Icons.local_library_rounded;
    if (lowerType.contains('cafe') || lowerType.contains('restaurant')) {
      return Icons.restaurant_rounded;
    }
    if (lowerType.contains('parking')) return Icons.local_parking_rounded;
    if (lowerType.contains('hostel')) return Icons.hotel_rounded;
    return Icons.place_rounded;
  }
}

