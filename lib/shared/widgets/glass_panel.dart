import 'dart:ui';

import 'package:flutter/material.dart';

/// Grouped content surface. Frosted glass is opt-in and reserved for the hero.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 16,
    this.tint,
    this.frosted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;
  final bool frosted;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    final fillColor =
        tint ??
        (frosted
            ? (dark
                  ? const Color(0xFF102433).withValues(alpha: .72)
                  : Colors.white.withValues(alpha: .78))
            : (dark ? const Color(0xFF101C27) : Colors.white));
    final borderColor = dark
        ? Colors.white.withValues(alpha: frosted ? .10 : .06)
        : const Color(0xFFD5DEE6);

    final panel = Container(
      decoration: BoxDecoration(color: fillColor, borderRadius: shape),
      foregroundDecoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(color: borderColor, width: .8),
      ),
      child: Padding(
        padding: padding,
        child: Material(color: Colors.transparent, child: child),
      ),
    );

    if (!frosted) {
      return ClipRRect(borderRadius: shape, child: panel);
    }

    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: panel,
      ),
    );
  }
}

class HarborSurface extends StatelessWidget {
  const HarborSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(padding: padding, radius: radius, child: child);
  }
}
