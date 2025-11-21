import 'package:flutter/material.dart';

class MapControls extends StatefulWidget {
  final bool isTrackingLocation;
  final VoidCallback onCampusCenter;
  final VoidCallback onMyLocation;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final double? gpsAccuracy;
  final bool isNavigating;

  const MapControls({
    super.key,
    required this.isTrackingLocation,
    required this.onCampusCenter,
    required this.onMyLocation,
    required this.onZoomIn,
    required this.onZoomOut,
    this.gpsAccuracy,
    this.isNavigating = false,
  });

  @override
  State<MapControls> createState() => _MapControlsState();
}

class _MapControlsState extends State<MapControls>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(MapControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isTrackingLocation && !oldWidget.isTrackingLocation) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isTrackingLocation && oldWidget.isTrackingLocation) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getAccuracyColor() {
    if (widget.gpsAccuracy == null) return Colors.grey;
    final accuracy = widget.gpsAccuracy!;
    if (accuracy < 5) return Colors.green;
    if (accuracy < 10) return Colors.lightGreen;
    if (accuracy < 20) return Colors.orange;
    return Colors.red;
  }

  String _getAccuracyText() {
    if (widget.gpsAccuracy == null) return 'No GPS';
    final accuracy = widget.gpsAccuracy!;
    if (accuracy < 5) return 'Excellent';
    if (accuracy < 10) return 'Good';
    if (accuracy < 20) return 'Fair';
    return 'Poor';
  }

  Widget _buildControlButton({
    required String heroTag,
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    required String semanticsLabel,
    bool isActive = false,
    bool isPrimary = false,
    Widget? child,
  }) {
    return Semantics(
      label: semanticsLabel,
      button: true,
      child: Tooltip(
        message: tooltip,
        child: Material(
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(isPrimary ? 28 : 24),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(isPrimary ? 28 : 24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: isPrimary ? 56 : 48,
              height: isPrimary ? 56 : 48,
              decoration: BoxDecoration(
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(isPrimary ? 28 : 24),
                border: Border.all(
                  color: isActive
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child:
                  child ??
                  Icon(
                    icon,
                    color: isActive
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.onSurface,
                    size: isPrimary ? 28 : 24,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 16,
      right: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildControlButton(
            heroTag: 'campus',
            icon: Icons.school_rounded,
            onPressed: widget.onCampusCenter,
            tooltip: 'Center on Campus',
            semanticsLabel: 'Center map on campus',
          ),
          const SizedBox(height: 12),

          Semantics(
            label: widget.isTrackingLocation
                ? 'Location tracking active, tap to disable. GPS: ${_getAccuracyText()}'
                : 'Enable location tracking',
            button: true,
            child: Tooltip(
              message: widget.gpsAccuracy != null && !widget.isNavigating
                  ? 'GPS: ${_getAccuracyText()} (±${widget.gpsAccuracy!.toStringAsFixed(1)}m)'
                  : widget.isTrackingLocation
                  ? 'Tracking Location'
                  : 'Find My Location',
              child: Material(
                elevation: 4,
                shadowColor: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(28),
                child: InkWell(
                  onTap: widget.onMyLocation,
                  borderRadius: BorderRadius.circular(28),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: widget.isTrackingLocation
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color:
                            widget.gpsAccuracy != null && !widget.isNavigating
                            ? _getAccuracyColor()
                            : widget.isTrackingLocation
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(
                                context,
                              ).colorScheme.outline.withOpacity(0.2),
                        width:
                            widget.gpsAccuracy != null && !widget.isNavigating
                            ? 3
                            : 1.5,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        widget.isTrackingLocation
                            ? ScaleTransition(
                                scale: _pulseAnimation,
                                child: Icon(
                                  Icons.my_location_rounded,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                  size: 28,
                                ),
                              )
                            : Icon(
                                Icons.location_searching_rounded,
                                color: Theme.of(context).colorScheme.onSurface,
                                size: 28,
                              ),

                        if (widget.gpsAccuracy != null && !widget.isNavigating)
                          Positioned(
                            bottom: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: _getAccuracyColor(),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${widget.gpsAccuracy!.toStringAsFixed(0)}m',
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildControlButton(
            heroTag: 'zoom_in',
            icon: Icons.add_rounded,
            onPressed: widget.onZoomIn,
            tooltip: 'Zoom In',
            semanticsLabel: 'Zoom in on map',
          ),
          const SizedBox(height: 12),
          _buildControlButton(
            heroTag: 'zoom_out',
            icon: Icons.remove_rounded,
            onPressed: widget.onZoomOut,
            tooltip: 'Zoom Out',
            semanticsLabel: 'Zoom out on map',
          ),
        ],
      ),
    );
  }
}

