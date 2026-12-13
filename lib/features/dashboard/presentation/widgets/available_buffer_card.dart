import 'package:flutter/material.dart';

import '../../../../core/motion/harbor_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glass_panel.dart';

class AvailableBufferCard extends StatelessWidget {
  const AvailableBufferCard({
    super.key,
    required this.amount,
    required this.currencyCode,
    required this.subtitle,
    this.coverage = 0.42,
    this.hasStartingMoney = true,
    this.nextName,
    this.nextDetail,
    this.nextAmount,
    this.onNextTap,
    this.onEnterStartingMoney,
  });

  final int amount;
  final String currencyCode;
  final String subtitle;
  final double coverage;
  final bool hasStartingMoney;
  final String? nextName;
  final String? nextDetail;
  final int? nextAmount;
  final VoidCallback? onNextTap;
  final VoidCallback? onEnterStartingMoney;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill = coverage.clamp(0.08, 1.0);
    final amountLabel = formatMoney(amount, currencyCode);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: GlassPanel(
        frosted: true,
        radius: 18,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Money you entered',
              style: context.harborMutedText(
                fontSize: 13,
                alpha: 0.62,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: HarborMotion.of(context, HarborMotion.content),
              switchInCurve: HarborMotion.curve,
              child: Text(
                amountLabel,
                key: ValueKey('$amount-$currencyCode'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.1,
                  height: 1.05,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: context
                  .harborMutedText(fontSize: 13, alpha: 0.64)
                  .copyWith(height: 1.35),
            ),
            if (!hasStartingMoney && onEnterStartingMoney != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onEnterStartingMoney,
                child: const Text('Enter starting money'),
              ),
            ],
            if (hasStartingMoney) ...[
              const SizedBox(height: 14),
              Text(
                'Upcoming bills covered',
                style: context.harborMutedText(fontSize: 12, alpha: .55),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fill),
                  duration: HarborMotion.of(context, HarborMotion.content),
                  curve: HarborMotion.curve,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 4,
                    backgroundColor: scheme.onSurface.withValues(alpha: .08),
                    color: amount <= 0
                        ? scheme.primary.withValues(alpha: .45)
                        : fill >= 1
                        ? AppTheme.safe
                        : fill < .45
                        ? AppTheme.dueSoon
                        : scheme.primary,
                  ),
                ),
              ),
            ],
            if (nextName != null && nextAmount != null) ...[
              const SizedBox(height: 16),
              Divider(height: 1, color: theme.dividerColor),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label:
                    'Next due. $nextName. ${nextDetail ?? ''} ${formatMoney(nextAmount!, currencyCode)}',
                child: InkWell(
                  onTap: onNextTap,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next due',
                              style: context.harborMutedText(
                                fontSize: 12,
                                alpha: .55,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              nextName!,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (nextDetail != null)
                              Text(
                                nextDetail!,
                                style: context.harborMutedText(
                                  fontSize: 12,
                                  alpha: .58,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        formatMoney(nextAmount!, currencyCode),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (onNextTap != null) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurface.withValues(alpha: .4),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
