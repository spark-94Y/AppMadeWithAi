import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BounceButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scaleEffect;
  final Duration duration;

  const BounceButton({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scaleEffect = 0.90, // Slightly more pronounced bounce
    this.duration = const Duration(milliseconds: 100),
  });

  @override
  State<BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<BounceButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _scale = Tween<double>(begin: 1.0, end: widget.scaleEffect).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap != null ? () async {
        // We wait for the quick bounce animation before firing the logic
        // This ensures the user sees the feedback before navigation/sheets open
        await _controller.forward();
        await _controller.reverse();
        widget.onTap!();
      } : null,
      onLongPress: widget.onLongPress != null ? () {
        HapticFeedback.mediumImpact();
        widget.onLongPress!();
      } : null,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}
