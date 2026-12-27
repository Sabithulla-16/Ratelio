import 'package:flutter/material.dart';
import '../theme/ratelio_theme.dart';

/// Soft pulsing placeholder box used in loading skeleton states.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final base = context.isDark
            ? const Color(0xFF253543)
            : const Color(0xFFE2E8F0);
        final highlight = context.isDark
            ? const Color(0xFF304456)
            : const Color(0xFFF1F5F9);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(base, highlight, _controller.value) ?? c.border,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}
