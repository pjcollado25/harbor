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
    this.showDivider = false,
  });

  final String name;
  final String detail;
  final int amount;
  final String currencyCode;
  final String category;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = AppTheme.categoryTint(category);
    final overdue = detail.toLowerCase().contains('overdue');
    return Semantics(
      button: onTap != null,
      label: '$name. $detail. ${formatMoney(amount, currencyCode)}',
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_categoryIcon(category), color: tint, size: 18),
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
                        const SizedBox(height: 3),
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context
                              .harborMutedText(fontSize: 12, alpha: 0.58)
                              .copyWith(color: overdue ? scheme.error : null),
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
          if (showDivider)
            Divider(
              height: 1,
              indent: 62,
              color: theme.dividerColor.withValues(alpha: .8),
            ),
        ],
      ),
    );
  }
}

IconData categoryIconFor(String category) => _categoryIcon(category);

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
