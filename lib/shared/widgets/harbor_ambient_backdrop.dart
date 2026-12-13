import 'package:flutter/material.dart';

/// Quiet water canvas. One top light, no decorative orbs.
class HarborAmbientBackdrop extends StatelessWidget {
  const HarborAmbientBackdrop({super.key, required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0C1C28), Color(0xFF07131C), Color(0xFF061018)]
              : const [Color(0xFFF7FAFB), Color(0xFFF3F6F8), Color(0xFFEEF3F6)],
        ),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: IgnorePointer(
          child: Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  (dark ? const Color(0xFF1A3A52) : const Color(0xFFD7E8F2))
                      .withValues(alpha: dark ? .55 : .7),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
