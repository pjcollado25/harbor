import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

/// A single onboarding benefit slide.
///
/// Renders a full-screen centered layout with a large icon, bold headline,
/// and muted body copy, matching the Harbor matte-dark design language.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    super.key,
    required this.icon,
    required this.headline,
    required this.body,
    this.badge,
    this.preview,
  });

  final IconData icon;
  final String headline;
  final String body;
  final String? badge;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (badge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.primary.withValues(alpha: .3),
                ),
              ),
              child: Text(
                badge!,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Icon badge
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .10),
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.onSurface.withValues(alpha: .15),
              ),
            ),
            child: Icon(icon, size: 38, color: colors.primary),
          ),
          const SizedBox(height: 24),

          // Headline
          Text(
            headline,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -.5,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 12),

          // Body copy
          Text(
            body,
            textAlign: TextAlign.center,
            style: context.harborMutedText(fontSize: 14).copyWith(
              height: 1.45,
            ),
          ),

          if (preview != null) ...[
            const SizedBox(height: 24),
            preview!,
          ],
        ],
      ),
    );
  }
}
