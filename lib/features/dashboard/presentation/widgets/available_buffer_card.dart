import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';

class AvailableBufferCard extends StatelessWidget {
  const AvailableBufferCard({
    super.key,
    required this.amount,
    required this.currencyCode,
    required this.subtitle,
  });

  final int amount;
  final String currencyCode;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final light = theme.brightness == Brightness.light;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: light ? Border.all(color: scheme.outline) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Buffer',
            style: context.harborMutedText(
              fontSize: 14,
              alpha: 0.55,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            formatMoney(amount, currencyCode),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 38,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.2,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: context.harborMutedText(fontSize: 13, alpha: 0.55).copyWith(
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
