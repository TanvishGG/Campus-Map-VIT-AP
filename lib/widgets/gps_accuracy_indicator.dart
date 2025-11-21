import 'package:flutter/material.dart';

class GpsAccuracyIndicator extends StatefulWidget {
  final double? accuracy;

  const GpsAccuracyIndicator({super.key, this.accuracy});

  @override
  State<GpsAccuracyIndicator> createState() => _GpsAccuracyIndicatorState();
}

class _GpsAccuracyIndicatorState extends State<GpsAccuracyIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _getAccuracyText() {
    if (widget.accuracy == null) return 'No GPS';
    if (widget.accuracy! < 5) return 'Excellent';
    if (widget.accuracy! < 10) return 'Good';
    if (widget.accuracy! < 20) return 'Fair';
    return 'Poor';
  }

  Color _getAccuracyColor() {
    if (widget.accuracy == null) return Colors.grey;
    if (widget.accuracy! < 5) return Colors.green;
    if (widget.accuracy! < 10) return Colors.lightGreen;
    if (widget.accuracy! < 20) return Colors.orange;
    return Colors.red;
  }

  IconData _getAccuracyIcon() {
    if (widget.accuracy == null) return Icons.gps_off_rounded;
    if (widget.accuracy! < 5) return Icons.gps_fixed_rounded;
    if (widget.accuracy! < 10) return Icons.gps_fixed_rounded;
    if (widget.accuracy! < 20) return Icons.gps_not_fixed_rounded;
    return Icons.gps_not_fixed_rounded;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.accuracy == null) return const SizedBox.shrink();

    return Positioned(
      bottom: 286,
      right: 16,
      child: Semantics(
        label:
            'GPS accuracy: ${_getAccuracyText()}, ${widget.accuracy!.toStringAsFixed(1)} meters',
        child: ScaleTransition(
          scale: _pulseAnimation,
          child: Tooltip(
            message:
                'GPS: ${_getAccuracyText()} (±${widget.accuracy!.toStringAsFixed(1)}m)',
            child: Material(
              elevation: 4,
              shape: const CircleBorder(),
              shadowColor: Colors.black.withOpacity(0.3),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.surface,
                  border: Border.all(
                    color: _getAccuracyColor().withOpacity(0.5),
                    width: 3,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      _getAccuracyIcon(),
                      size: 28,
                      color: _getAccuracyColor(),
                    ),
                    Positioned(
                      bottom: 8,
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
                          '${widget.accuracy!.toStringAsFixed(0)}m',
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
    );
  }
}

