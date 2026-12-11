import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class ObligationRow extends StatelessWidget {
  const ObligationRow({
    super.key,
    required this.name,
    required this.detail,
    required this.amount,
    required this.currencyCode,
    required this.category,
    this.onTap,
  });

  final String name;
  final String detail;
  final int amount;
  final String currencyCode;
  final String category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final light = theme.brightness == Brightness.light;
    final iconWell = light
        ? scheme.outline.withValues(alpha: 0.35)
        : scheme.onSurface.withValues(alpha: 0.08);
    return Semantics(
      button: onTap != null,
      label: '$name. $detail. ${formatMoney(amount, currencyCode)}',
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: light ? BorderSide(color: scheme.outline) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconWell,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _categoryIcon(category),
                    color: context.harborOnSurface(0.62),
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.harborMutedText(
                          fontSize: 12,
                          alpha: 0.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 112),
                  child: Text(
                    formatMoney(amount, currencyCode),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _categoryIcon(String category) => switch (category.toLowerCase()) {
  'housing' || 'home' || 'rent' => Icons.home_outlined,
  'utilities' || 'internet' || 'power' => Icons.bolt_outlined,
  'food' => Icons.restaurant_outlined,
  'transport' => Icons.directions_bus_outlined,
  'subscriptions' => Icons.subscriptions_outlined,
  'health' => Icons.health_and_safety_outlined,
  'insurance' => Icons.shield_outlined,
  _ => Icons.receipt_long_outlined,
};
